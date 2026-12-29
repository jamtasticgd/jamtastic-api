# frozen_string_literal: true

require "rails_helper"

RSpec.describe Accounts::Destroy do
  let_it_be(:account, refind: true) { create(:account) }
  let_it_be(:owned_team) { create(:team, :with_event, :with_owner, owner: account) }
  let_it_be(:joined_team) { create(:team, :with_event, :with_owner) }

  before_all do
    create(:known_skill, account:)
    create(:team_member, team: joined_team, account:)
    create(:team_member, team: owned_team, account: create(:account))
  end

  describe ".call" do
    context "when the account owns a team and joined another" do
      it "deletes the account" do
        described_class.call(account:)

        expect(Account.exists?(account.id)).to be(false)
      end

      it "deletes the team it owns" do
        described_class.call(account:)

        expect(Team.exists?(owned_team.id)).to be(false)
      end

      it "keeps the team it joined without its membership" do
        described_class.call(account:)

        expect(joined_team.reload.team_members.by_account(account)).to be_empty
      end
    end

    context "when the account owns teams in several jams" do
      let!(:other_team) { create(:team, :with_event, :with_owner, owner: account) }

      it "deletes every team it owns" do
        described_class.call(account:)

        expect(Team.where(id: [owned_team.id, other_team.id])).to be_empty
      end

      it "updates the team count of each jam" do
        described_class.call(account:)

        expect(Event.where(id: [owned_team.event_id, other_team.event_id]).pluck(:teams_count)).to eq([0, 0])
      end
    end

    context "when the account has login keys" do
      before do
        account.jwt_refresh_keys.create!(key: "refresh", deadline: 1.day.from_now)
        account.create_verification_key!(key: "verify")
      end

      it "deletes the account" do
        described_class.call(account:)

        expect(Account.exists?(account.id)).to be(false)
      end
    end
  end
end
