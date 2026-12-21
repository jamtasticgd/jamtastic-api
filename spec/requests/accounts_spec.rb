# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Accounts" do
  describe "GET /me" do
    context "when the access token expired" do
      it "returns unauthorized" do
        headers = login_as(create(:account))

        travel 2.hours do
          get "/me", headers: headers
        end

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when logged in" do
      it "returns the account" do
        account = create(:account, telegram: "ana")
        create(:known_skill, account:, skill: "audio")
        headers = login_as(account)

        get "/me", headers: headers

        expect(response.parsed_body["account"])
          .to include("id" => account.id, "telegram" => "ana", "skills" => ["audio"], "admin" => false)
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        get "/me", headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH /me" do
    context "when the data is valid" do
      it "updates the name and replaces the skills" do
        account = create(:account)
        create(:known_skill, account:, skill: "code")
        headers = login_as(account)

        patch "/me", params: { account: { name: "Ana", skills: ["art", "writing"] } }.to_json, headers: headers

        expect(response.parsed_body["account"]).to include("name" => "Ana", "skills" => ["art", "writing"])
      end
    end

    context "when an account from before names were required changes only its skills" do
      it "updates the skills" do
        account = create(:account)
        account.update_column(:name, nil)
        headers = login_as(account)

        patch "/me", params: { account: { skills: ["art"] } }.to_json, headers: headers

        expect(response.parsed_body.dig("account", "skills")).to eq(["art"])
      end
    end

    context "when the name is blank" do
      it "returns the error" do
        headers = login_as(create(:account))

        patch "/me", params: { account: { name: "" } }.to_json, headers: headers

        expect(response.parsed_body["errors"]).to eq([{ "field" => "name", "message" => "não pode ficar em branco" }])
      end
    end
  end
end
