# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Event teams" do
  let_it_be(:event) { create(:event, name: "Jam de Verão") }

  describe "GET /events/:event_id/teams" do
    context "when the event and another have teams" do
      before_all do
        create(:team, :with_owner, event:, name: "Old", created_at: 2.days.ago)
        create(:team, :with_owner, event:, name: "New", created_at: 1.day.ago)
        create(:team, :closed, :with_owner, event:, name: "Closed", created_at: 1.hour.ago)
        create(:team, :with_event, :with_owner, name: "Elsewhere")
      end

      it "lists only its teams, open first and newest first" do
        get "/events/#{event.id}/teams", headers: json_headers

        expect(response.parsed_body["teams"].pluck("name")).to eq(["New", "Old", "Closed"])
      end

      it "includes the event in each team" do
        get "/events/#{event.id}/teams", headers: json_headers

        expect(response.parsed_body["teams"].pluck("event").uniq)
          .to eq([event.as_json(only: ["id", "name", "starts_at", "ends_at"])])
      end
    end

    context "when the event doesn't exist" do
      it "returns not found" do
        get "/events/#{SecureRandom.uuid}/teams", headers: json_headers

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "POST /events/:event_id/teams" do
    let(:params) { { team: { name: "Pixel", description: "Jam", approve_new_members: false, skills: ["code"] } } }

    context "when logged in" do
      it "creates the team in the event, owned by the account" do
        account = create(:account)

        post "/events/#{event.id}/teams", params: params.to_json, headers: login_as(account)

        expect(response.parsed_body["team"])
          .to include("name" => "Pixel", "owner" => { "id" => account.id, "name" => account.name },
                      "event" => event.as_json(only: ["id", "name", "starts_at", "ends_at"]))
      end
    end

    context "when the event has ended" do
      it "returns the error and creates nothing" do
        post "/events/#{create(:event, :past).id}/teams", params: params.to_json, headers: login_as(create(:account))

        expect([response.status, Team.count]).to eq([422, 0])
      end
    end

    context "when the data is invalid" do
      it "returns the errors by field" do
        params[:team][:name] = ""

        post "/events/#{event.id}/teams", params: params.to_json, headers: login_as(create(:account))

        expect(response.parsed_body["errors"].pluck("field")).to eq(["name"])
      end
    end

    context "when the event doesn't exist" do
      it "returns not found" do
        post "/events/#{SecureRandom.uuid}/teams", params: params.to_json, headers: login_as(create(:account))

        expect(response).to have_http_status(:not_found)
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        post "/events/#{event.id}/teams", params: params.to_json, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
