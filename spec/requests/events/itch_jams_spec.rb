# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Events::ItchJams" do
  let_it_be(:admin) { create(:account, :admin) }

  before do
    stub_request(:get, "https://itch.io/jam/jam-and-friends")
      .to_return(body: file_fixture("itch_io/jam.html").read)
  end

  describe "GET /events/itch_jam" do
    context "when an admin asks for a jam" do
      it "returns its link, name and dates" do
        get "/events/itch_jam", params: { url: "https://itch.io/jam/jam-and-friends" }, headers: login_as(admin)

        expect(response.parsed_body["itch_jam"]).to eq(
          "url" => "https://itch.io/jam/jam-and-friends", "name" => "Jam & Friends 2027",
          "starts_at" => "2026-12-31T23:00:00.000Z", "ends_at" => "2027-12-31T22:59:59.000Z"
        )
      end

      it "creates no event" do
        expect {
          get "/events/itch_jam", params: { url: "https://itch.io/jam/jam-and-friends" }, headers: login_as(admin)
        }.not_to change(Event, :count)
      end
    end

    context "when the link isn't an itch.io jam" do
      it "returns the error" do
        get "/events/itch_jam", params: { url: "https://example.com" }, headers: login_as(admin)

        expect([response.status, response.parsed_body["errors"].first["message"]])
          .to eq([422, "Este não é o link de uma jam do itch.io."])
      end
    end

    context "when the link is missing" do
      it "returns an error on url" do
        get "/events/itch_jam", headers: login_as(admin)

        expect(response.parsed_body["errors"].pluck("field")).to eq(["url"])
      end
    end

    context "when an account that isn't admin asks" do
      before do
        get "/events/itch_jam", params: { url: "https://itch.io/jam/jam-and-friends" },
                                headers: login_as(create(:account))
      end

      it "returns forbidden" do
        expect(response).to have_http_status(:forbidden)
      end

      it "doesn't call itch.io" do
        expect(a_request(:get, "https://itch.io/jam/jam-and-friends")).not_to have_been_made
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        get "/events/itch_jam", params: { url: "https://itch.io/jam/jam-and-friends" }, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
