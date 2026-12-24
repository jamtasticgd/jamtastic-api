# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Event team memberships" do
  let_it_be(:owner) { create(:account) }
  let_it_be(:team, refind: true) { create(:team, :with_event, :approving_members, :with_owner, owner:) }

  describe "POST /events/:event_slug/teams/:team_slug/memberships" do
    context "when the team approves new members" do
      it "creates a pending membership" do
        headers = login_as(create(:account))

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships", headers: headers

        expect(response.parsed_body["membership"]).to include("kind" => "member", "approved" => false)
      end
    end

    context "when the team takes anyone" do
      before { team.update!(approve_new_members: false) }

      it "creates an approved membership" do
        headers = login_as(create(:account))

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships", headers: headers

        expect(response.parsed_body.dig("membership", "approved")).to be(true)
      end
    end

    context "when the team is closed" do
      before { team.update!(closed: true) }

      it "returns the error" do
        headers = login_as(create(:account))

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships", headers: headers

        expect(response.parsed_body["errors"])
          .to eq([{ "field" => nil, "message" => "Este time está fechado e não aceita novos membros." }])
      end
    end

    context "when the team's jam has ended" do
      before { team.event.update!(starts_at: 10.days.ago, ends_at: 7.days.ago) }

      it "returns the error" do
        headers = login_as(create(:account))

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships", headers: headers

        expect(response.parsed_body["errors"])
          .to eq([{ "field" => nil, "message" => "Esta jam já terminou e não aceita novos membros." }])
      end
    end

    context "when the team is in another event" do
      it "returns not found" do
        post "/events/#{create(:event).slug}/teams/#{team.slug}/memberships", headers: login_as(create(:account))

        expect(response).to have_http_status(:not_found)
      end
    end

    context "when the account is already in the team" do
      it "returns the error" do
        headers = login_as(owner)

        post "/events/#{team.event.slug}/teams/#{team.slug}/memberships", headers: headers

        expect(response.parsed_body["errors"])
          .to eq([{ "field" => nil, "message" => "Você já faz parte deste time." }])
      end
    end
  end

  describe "DELETE /events/:event_slug/teams/:team_slug/memberships/:id" do
    let_it_be(:member) { create(:account) }
    let_it_be(:membership) { create(:team_member, team:, account: member) }

    context "when the member leaves" do
      it "removes the membership" do
        headers = login_as(member)

        delete "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{membership.id}", headers: headers

        expect(TeamMember.exists?(membership.id)).to be(false)
      end
    end

    context "when the membership is in another team" do
      it "returns not found" do
        other = create(:team, :with_owner, event: team.event)

        delete "/events/#{team.event.slug}/teams/#{other.slug}/memberships/#{membership.id}", headers: login_as(member)

        expect(response).to have_http_status(:not_found)
      end
    end

    context "when the owner removes a member" do
      it "removes the membership" do
        headers = login_as(owner)

        delete "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{membership.id}", headers: headers

        expect(TeamMember.exists?(membership.id)).to be(false)
      end
    end

    context "when the owner removes their own membership" do
      it "returns forbidden" do
        headers = login_as(owner)

        delete "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{team.owner_membership.id}", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when another member removes someone" do
      it "returns forbidden" do
        other = create(:account)
        create(:team_member, team:, account: other)
        headers = login_as(other)

        delete "/events/#{team.event.slug}/teams/#{team.slug}/memberships/#{membership.id}", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
