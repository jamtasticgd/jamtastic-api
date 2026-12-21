# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Teams" do
  let_it_be(:owner) { create(:account, name: "Ana") }
  let_it_be(:team, refind: true) do
    create(:team, :approving_members, :with_owner, owner:, created_at: 1.day.ago).tap do |team|
      create(:needed_skill, team:, skill: "art")
    end
  end

  describe "GET /teams" do
    context "when there are teams" do
      before { create(:team, :with_owner, name: "Newest") }

      it "lists them newest first with their owner and wanted skills" do
        get "/teams", headers: json_headers

        expect(response.parsed_body["teams"].map { |team| team.slice("name", "skills", "members_count") })
          .to eq([{ "name" => "Newest", "skills" => [], "members_count" => 1 },
                  { "name" => team.name, "skills" => ["art"], "members_count" => 1 }])
      end
    end

    context "when the newest team is closed" do
      before { create(:team, :closed, :with_owner, name: "Closed") }

      it "lists it after the open ones" do
        get "/teams", headers: json_headers

        expect(response.parsed_body["teams"].map { |team| team.slice("name", "closed") })
          .to eq([{ "name" => team.name, "closed" => false }, { "name" => "Closed", "closed" => true }])
      end
    end
  end

  describe "GET /teams/:id" do
    let_it_be(:pending_account) { create(:account) }

    before_all { create(:team_member, :pending, team:, account: pending_account) }

    context "when not logged in" do
      it "hides pending members and has no membership" do
        get "/teams/#{team.id}", headers: json_headers

        expect(response.parsed_body["team"].slice("membership", "pending_members")).to eq("membership" => nil)
      end
    end

    context "when the owner asks" do
      it "shows the pending members" do
        headers = login_as(owner)

        get "/teams/#{team.id}", headers: headers

        expect(response.parsed_body.dig("team", "pending_members").map { |member| member.dig("account", "id") })
          .to eq([pending_account.id])
      end
    end

    context "when a pending member asks" do
      it "shows their membership" do
        headers = login_as(pending_account)

        get "/teams/#{team.id}", headers: headers

        expect(response.parsed_body.dig("team", "membership")).to include("kind" => "member", "approved" => false)
      end
    end

    context "when the team doesn't exist" do
      it "returns not found" do
        get "/teams/#{SecureRandom.uuid}", headers: json_headers

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "POST /teams" do
    context "when logged in" do
      it "creates the team owned by the account" do
        account = create(:account)
        headers = login_as(account)

        post "/teams", params: { team: { name: "Pixel", description: "Jam", approve_new_members: false,
                                         skills: ["code"] } }.to_json, headers: headers

        expect(response.parsed_body["team"]).to include("name" => "Pixel", "skills" => ["code"],
                                                        "owner" => { "id" => account.id, "name" => account.name })
      end
    end

    context "when the data is invalid" do
      it "returns the errors by field" do
        headers = login_as(create(:account))

        post "/teams", params: { team: { name: "", description: "Jam", approve_new_members: false,
                                         skills: ["nope"] } }.to_json, headers: headers

        expect(response.parsed_body["errors"].pluck("field")).to contain_exactly("name", "skills")
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        post "/teams", params: { team: { name: "Pixel" } }.to_json, headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH /teams/:id" do
    context "when the owner changes it" do
      it "updates it and replaces the skills" do
        headers = login_as(owner)

        patch "/teams/#{team.id}", params: { team: { name: "Renamed", skills: ["audio"] } }.to_json, headers: headers

        expect(response.parsed_body["team"]).to include("name" => "Renamed", "skills" => ["audio"])
      end
    end

    context "when the owner closes it" do
      it "marks it closed" do
        headers = login_as(owner)

        patch "/teams/#{team.id}", params: { team: { closed: true } }.to_json, headers: headers

        expect(response.parsed_body.dig("team", "closed")).to be(true)
      end
    end

    context "when someone else changes it" do
      it "returns forbidden" do
        headers = login_as(create(:account))

        patch "/teams/#{team.id}", params: { team: { name: "Renamed" } }.to_json, headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "DELETE /teams/:id" do
    context "when the owner deletes it" do
      it "deletes the team" do
        headers = login_as(owner)

        delete "/teams/#{team.id}", headers: headers

        expect(Team.exists?(team.id)).to be(false)
      end
    end

    context "when someone else deletes it" do
      it "returns forbidden" do
        headers = login_as(create(:account))

        delete "/teams/#{team.id}", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
