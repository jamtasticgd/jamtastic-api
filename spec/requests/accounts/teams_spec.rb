# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Account teams" do
  describe "GET /me/teams" do
    let_it_be(:account) { create(:account) }
    let_it_be(:event) { create(:event, name: "Jam de Verão") }

    context "when logged in" do
      let_it_be(:owned) { create(:team, :with_owner, owner: account, event:, name: "Owned", created_at: 3.days.ago) }
      let_it_be(:joined) { create(:team, :with_owner, event:, name: "Joined", created_at: 2.days.ago) }
      let_it_be(:pending) do
        create(:team, :approving_members, :with_owner, event:, name: "Pending", created_at: 1.day.ago)
      end

      before_all do
        create(:team_member, team: joined, account:)
        create(:team_member, :pending, team: pending, account:)
        create(:team, :with_event, :with_owner, name: "Other")
      end

      it "lists the account's teams newest first with its membership" do
        get "/me/teams", headers: login_as(account)

        memberships = response.parsed_body["teams"].map { |team| [team["name"], team["membership"].except("id")] }

        expect(memberships).to eq([["Pending", { "kind" => "member", "approved" => false }],
                                   ["Joined", { "kind" => "member", "approved" => true }],
                                   ["Owned", { "kind" => "admin", "approved" => true }]])
      end
    end

    context "when logged in and owning a team" do
      before_all { create(:team, :with_owner, owner: account, event:) }

      it "includes each team's event" do
        get "/me/teams", headers: login_as(account)

        expect(response.parsed_body["teams"].pluck("event").uniq).to eq([{ "id" => event.id,
                                                                           "name" => "Jam de Verão" }])
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        get "/me/teams", headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
