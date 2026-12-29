# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin teams" do
  let_it_be(:admin) { create(:account, :admin) }
  let_it_be(:owner) { create(:account, email: "owner@example.com", telegram: "dono") }
  let_it_be(:pending_account) { create(:account) }
  let_it_be(:team, refind: true) do
    create(:team, :with_event, :approving_members, :with_owner, owner:, name: "Pixel Pirates", created_at: 1.day.ago)
  end

  before_all { create(:team_member, :pending, team:, account: pending_account) }

  describe "GET /admin/teams" do
    context "when an admin lists them" do
      before { create(:team, :with_event, :with_owner, name: "Newest") }

      it "returns every team newest first" do
        headers = login_as(admin)

        get "/admin/teams", headers: headers

        expect(response.parsed_body["teams"].pluck("name")).to eq(["Newest", "Pixel Pirates"])
      end

      it "returns the owner's contact details" do
        headers = login_as(admin)

        get "/admin/teams", headers: headers

        expect(response.parsed_body["teams"].last["owner"])
          .to include("email" => "owner@example.com", "telegram" => "dono")
      end
    end

    context "when the teams belong to different jams" do
      before { create(:team, :with_owner, name: "Newest", event: create(:event, name: "Jam de Outono")) }

      it "returns the jam of each team" do
        headers = login_as(admin)

        get "/admin/teams", headers: headers

        expect(response.parsed_body["teams"].map { |listed| listed.dig("event", "name") })
          .to eq(["Jam de Outono", team.event.name])
      end
    end

    context "when an admin searches" do
      before { create(:team, :with_event, :with_owner, name: "Lua de Papel") }

      it "returns the teams whose name matches" do
        headers = login_as(admin)

        get "/admin/teams", params: { q: "pirates" }, headers: headers

        expect(response.parsed_body["teams"].pluck("id")).to eq([team.id])
      end
    end

    context "when an account that isn't admin lists them" do
      it "returns forbidden" do
        headers = login_as(owner)

        get "/admin/teams", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "GET /admin/teams/:id" do
    context "when an admin asks" do
      it "returns every member, owner first and pending ones last" do
        headers = login_as(admin)

        get "/admin/teams/#{team.id}", headers: headers

        members = response.parsed_body.dig("team", "members")

        expect(members.map { |member| [member.dig("account", "id"), member["approved"]] })
          .to eq([[owner.id, true], [pending_account.id, false]])
      end

      it "returns the team's jam" do
        headers = login_as(admin)

        get "/admin/teams/#{team.id}", headers: headers

        expect(response.parsed_body.dig("team", "event", "slug")).to eq(team.event.slug)
      end
    end
  end

  describe "DELETE /admin/teams/:id" do
    context "when an admin deletes it" do
      it "deletes the team" do
        headers = login_as(admin)

        delete "/admin/teams/#{team.id}", headers: headers

        expect(Team.exists?(team.id)).to be(false)
      end
    end

    context "when an account that isn't admin deletes it" do
      it "keeps the team" do
        headers = login_as(pending_account)

        delete "/admin/teams/#{team.id}", headers: headers

        expect(Team.exists?(team.id)).to be(true)
      end
    end
  end
end
