# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Events" do
  let_it_be(:admin) { create(:account, :admin) }

  describe "GET /events" do
    context "when there are running, upcoming and past events" do
      before_all do
        create(:event, :past, name: "Old", starts_at: 3.weeks.ago, ends_at: 20.days.ago)
        create(:event, :past, name: "Recent past")
        create(:event, :upcoming, name: "Later", starts_at: 3.weeks.from_now, ends_at: 22.days.from_now)
        create(:event, :upcoming, name: "Soon")
        create(:event, name: "Running")
      end

      it "lists the running one, then upcoming by start, then past newest first" do
        get "/events", headers: json_headers

        expect(response.parsed_body["events"].pluck("name")).to eq(["Running", "Soon", "Later", "Recent past", "Old"])
      end
    end

    context "when an event has teams" do
      before_all { create(:team, :with_owner, event: create(:event, name: "Jam", theme: "Mar")) }

      it "returns its details and teams count" do
        get "/events", headers: json_headers

        expect(response.parsed_body["events"].first).to include("name" => "Jam", "theme" => "Mar", "teams_count" => 1,
                                                                "description" => nil)
      end
    end
  end

  describe "GET /events/:slug" do
    context "when it exists" do
      it "returns the event without logging in" do
        event = create(:event, name: "Jam")

        get "/events/#{event.slug}", headers: json_headers

        expect(response.parsed_body["event"].keys)
          .to contain_exactly("id", "slug", "name", "description", "theme", "starts_at", "ends_at",
                              "itch_io_url", "teams_count")
      end
    end

    context "when asked by id" do
      it "returns the event" do
        event = create(:event)

        get "/events/#{event.id}", headers: json_headers

        expect(response.parsed_body.dig("event", "slug")).to eq(event.slug)
      end
    end

    context "when it doesn't exist" do
      it "returns not found" do
        get "/events/nenhuma", headers: json_headers

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "POST /events" do
    let(:params) do
      { event: { name: "Jam", theme: "Mar", starts_at: 1.week.from_now.iso8601, ends_at: 10.days.from_now.iso8601 } }
    end

    context "when an admin creates one" do
      it "creates the event" do
        post "/events", params: params.to_json, headers: login_as(admin)

        expect(response.parsed_body["event"]).to include("name" => "Jam", "theme" => "Mar", "teams_count" => 0)
      end
    end

    context "when it comes from an itch.io jam" do
      it "keeps the jam's link" do
        params[:event][:itch_io_url] = "https://itch.io/jam/jam-and-friends/entries"

        post "/events", params: params.to_json, headers: login_as(admin)

        expect(response.parsed_body["event"]).to include("itch_io_url" => "https://itch.io/jam/jam-and-friends")
      end
    end

    context "when the itch.io link isn't a jam" do
      it "explains it in Portuguese" do
        params[:event][:itch_io_url] = "https://example.com/jam/x"

        post "/events", params: params.to_json, headers: login_as(admin)

        expect(response.parsed_body["errors"].first)
          .to eq("field" => "itch_io_url", "message" => "deve ser o link de uma jam do itch.io")
      end
    end

    context "when the data is invalid" do
      it "returns the errors by field" do
        params[:event].merge!(name: "", ends_at: params[:event][:starts_at])

        post "/events", params: params.to_json, headers: login_as(admin)

        expect(response.parsed_body["errors"].pluck("field")).to contain_exactly("name", "ends_at")
      end
    end

    context "when the end is before the start" do
      it "explains it in Portuguese" do
        params[:event][:ends_at] = 1.day.from_now.iso8601

        post "/events", params: params.to_json, headers: login_as(admin)

        expect(response.parsed_body["errors"].first)
          .to eq("field" => "ends_at", "message" => "deve ser depois do início")
      end
    end

    context "when an account that isn't admin creates one" do
      it "returns forbidden" do
        post "/events", params: params.to_json, headers: login_as(create(:account))

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        post "/events", params: params.to_json, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH /events/:slug" do
    let_it_be(:event, refind: true) { create(:event) }

    context "when an admin changes it" do
      it "updates it" do
        patch "/events/#{event.slug}", params: { event: { theme: "Fogo" } }.to_json, headers: login_as(admin)

        expect(response.parsed_body["event"]).to include("theme" => "Fogo")
      end
    end

    context "when the data is invalid" do
      it "returns the errors" do
        patch "/events/#{event.slug}", params: { event: { name: "" } }.to_json, headers: login_as(admin)

        expect(response.parsed_body["errors"].pluck("field")).to eq(["name"])
      end
    end

    context "when an account that isn't admin changes it" do
      it "returns forbidden" do
        patch "/events/#{event.slug}", params: { event: { theme: "Fogo" } }.to_json, headers: login_as(create(:account))

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        patch "/events/#{event.slug}", params: { event: { theme: "Fogo" } }.to_json, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "DELETE /events/:slug" do
    context "when an admin deletes an empty event" do
      it "deletes it" do
        event = create(:event)

        delete "/events/#{event.slug}", headers: login_as(admin)

        expect(Event.exists?(event.id)).to be(false)
      end
    end

    context "when the event has teams" do
      let_it_be(:event) { create(:event) }

      before_all { create(:team, :with_owner, event:) }

      it "returns the error and keeps the event" do
        delete "/events/#{event.slug}", headers: login_as(admin)

        expect([response.status, Event.exists?(event.id)]).to eq([422, true])
      end
    end

    context "when an account that isn't admin deletes it" do
      it "returns forbidden" do
        delete "/events/#{create(:event).slug}", headers: login_as(create(:account))

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        delete "/events/#{create(:event).slug}", headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
