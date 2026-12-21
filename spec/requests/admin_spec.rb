# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin endpoints" do
  describe "PATCH /groups/:name" do
    before_all { create(:group, name: "telegram", member_count: 300) }

    context "when an admin updates it" do
      it "updates the member count" do
        headers = login_as(create(:account, :admin))

        patch "/groups/telegram", params: { group: { member_count: 330 } }.to_json, headers: headers

        expect(response.parsed_body["group"]).to include("name" => "telegram", "member_count" => 330)
      end
    end

    context "when an account that isn't admin updates it" do
      it "returns forbidden" do
        headers = login_as(create(:account))

        patch "/groups/telegram", params: { group: { member_count: 1 } }.to_json, headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "POST /companies" do
    context "when an admin creates one" do
      it "creates the company" do
        headers = login_as(create(:account, :admin))

        post "/companies", params: { company: { name: "Indie Studio", url: "https://indie.example" } }.to_json,
                           headers: headers

        expect(response.parsed_body["company"]).to include("name" => "Indie Studio")
      end
    end

    context "when the name is taken" do
      before { create(:company, name: "Indie Studio") }

      it "returns the error" do
        headers = login_as(create(:account, :admin))

        post "/companies", params: { company: { name: "Indie Studio" } }.to_json, headers: headers

        expect(response.parsed_body["errors"].pluck("field")).to eq(["name"])
      end
    end

    context "when an account that isn't admin creates one" do
      it "returns forbidden" do
        headers = login_as(create(:account))

        post "/companies", params: { company: { name: "Indie Studio" } }.to_json, headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
