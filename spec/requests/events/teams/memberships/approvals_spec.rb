# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Event team membership approvals" do
  let_it_be(:owner) { create(:account) }
  let_it_be(:team) { create(:team, :with_event, :approving_members, :with_owner, owner:) }
  let_it_be(:membership, refind: true) { create(:team_member, :pending, team:, account: create(:account)) }

  describe "POST /events/:event_slug/teams/:team_slug/memberships/:membership_id/approval" do
    context "when the owner approves a pending member" do
      it "approves the membership" do
        headers = login_as(owner)

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{membership.id}/approval", headers: headers

        expect(membership.reload.approved?).to be(true)
      end
    end

    context "when the membership is already approved" do
      before { membership.update!(approved: true) }

      it "returns the error" do
        headers = login_as(owner)

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{membership.id}/approval", headers: headers

        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "when the team's jam has ended" do
      before { team.event.update!(starts_at: 10.days.ago, ends_at: 7.days.ago) }

      it "returns the error" do
        headers = login_as(owner)

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{membership.id}/approval", headers: headers

        expect(response.parsed_body["errors"])
          .to eq([{ "field" => nil, "message" => "Esta jam já terminou e não aceita novos membros." }])
      end
    end

    context "when the account doesn't own the team" do
      it "returns forbidden" do
        headers = login_as(membership.account)

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{membership.id}/approval", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
