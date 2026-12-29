# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin team memberships" do
  let_it_be(:admin) { create(:account, :admin) }
  let_it_be(:team) { create(:team, :with_event, :with_owner) }
  let_it_be(:membership) { create(:team_member, team:, account: create(:account)) }

  describe "DELETE /admin/teams/:team_id/memberships/:id" do
    context "when an admin removes a member" do
      it "removes the membership" do
        headers = login_as(admin)

        delete "/admin/teams/#{team.id}/memberships/#{membership.id}", headers: headers

        expect(TeamMember.exists?(membership.id)).to be(false)
      end
    end

    context "when an admin removes the owner" do
      it "returns forbidden" do
        headers = login_as(admin)

        delete "/admin/teams/#{team.id}/memberships/#{team.owner_membership.id}", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when the membership belongs to another team" do
      it "returns not found" do
        headers = login_as(admin)

        delete "/admin/teams/#{create(:team, :with_event).id}/memberships/#{membership.id}", headers: headers

        expect(response).to have_http_status(:not_found)
      end
    end

    context "when the team owner uses it" do
      it "keeps the membership" do
        headers = login_as(team.owner)

        delete "/admin/teams/#{team.id}/memberships/#{membership.id}", headers: headers

        expect(TeamMember.exists?(membership.id)).to be(true)
      end
    end
  end
end
