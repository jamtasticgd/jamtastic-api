# frozen_string_literal: true

require "rails_helper"

RSpec.describe Team do
  let_it_be(:owner) { create(:account) }
  let_it_be(:team) { create(:team, :with_owner, owner:) }

  describe ".by_owner" do
    context "when the account owns a team and is a member of another" do
      before { create(:team_member, team: create(:team, :with_owner), account: owner) }

      it "returns only the owned team" do
        expect(described_class.by_owner(owner)).to eq([team])
      end
    end
  end

  describe ".by_member" do
    context "when the account owns a team, joined another and waits on a third" do
      let_it_be(:joined) { create(:team, :with_owner) }
      let_it_be(:pending) { create(:team, :with_owner) }

      before do
        create(:team_member, team: joined, account: owner)
        create(:team_member, :pending, team: pending, account: owner)
        create(:team, :with_owner)
      end

      it "returns the three teams" do
        expect(described_class.by_member(owner)).to contain_exactly(team, joined, pending)
      end
    end
  end

  describe "#members_count" do
    context "when there are approved and pending members" do
      before do
        create(:team_member, team:, account: create(:account))
        create(:team_member, :pending, team:, account: create(:account))
      end

      it "counts the approved ones" do
        expect(team.reload.members_count).to eq(2)
      end
    end
  end
end
