# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Account teams" do
  describe "GET /me/teams" do
    let_it_be(:account) { create(:account) }

    context "when logged in" do
      let_it_be(:owned) { create(:team, :with_owner, owner: account, name: "Owned", created_at: 3.days.ago) }
      let_it_be(:joined) { create(:team, :with_owner, name: "Joined", created_at: 2.days.ago) }
      let_it_be(:pending) { create(:team, :approving_members, :with_owner, name: "Pending", created_at: 1.day.ago) }

      before_all do
        create(:team_member, team: joined, account:)
        create(:team_member, :pending, team: pending, account:)
        create(:team, :with_owner, name: "Other")
      end

      it "lists the account's teams newest first with its membership" do
        get "/me/teams", headers: login_as(account)

        memberships = response.parsed_body["teams"].map { |team| [team["name"], team["membership"].except("id")] }

        expect(memberships).to eq([["Pending", { "kind" => "member", "approved" => false }],
                                   ["Joined", { "kind" => "member", "approved" => true }],
                                   ["Owned", { "kind" => "admin", "approved" => true }]])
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
