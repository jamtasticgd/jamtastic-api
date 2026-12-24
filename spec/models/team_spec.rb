# frozen_string_literal: true

require "rails_helper"

RSpec.describe Team do
  let_it_be(:owner) { create(:account) }
  let_it_be(:event) { create(:event) }
  let_it_be(:team) { create(:team, :with_owner, owner:, event:) }

  describe ".by_event" do
    context "when another event has a team" do
      before { create(:team, :with_event) }

      it "returns only the event's teams" do
        expect(described_class.by_event(event)).to eq([team])
      end
    end
  end

  describe ".by_owner" do
    context "when the account owns a team and is a member of another" do
      before { create(:team_member, team: create(:team, :with_event, :with_owner), account: owner) }

      it "returns only the owned team" do
        expect(described_class.by_owner(owner)).to eq([team])
      end
    end
  end

  describe ".by_member" do
    context "when the account owns a team, joined another and waits on a third" do
      let_it_be(:joined) { create(:team, :with_event, :with_owner) }
      let_it_be(:pending) { create(:team, :with_event, :with_owner) }

      before do
        create(:team_member, team: joined, account: owner)
        create(:team_member, :pending, team: pending, account: owner)
        create(:team, :with_event, :with_owner)
      end

      it "returns the three teams" do
        expect(described_class.by_member(owner)).to contain_exactly(team, joined, pending)
      end
    end
  end

  describe "validations" do
    context "when there is no event" do
      it "is invalid" do
        expect(build(:team)).to be_invalid
      end
    end
  end

  describe "#slug" do
    context "when another team of the event has the same name" do
      before { create(:team, event:, name: "Pixel Pirates") }

      it "gets a number" do
        expect(create(:team, event:, name: "Pixel Pirates").slug).to eq("pixel-pirates-2")
      end
    end

    context "when a team of another event has the same name" do
      before { create(:team, :with_event, name: "Pixel Pirates") }

      it "is the plain name" do
        expect(create(:team, event:, name: "Pixel Pirates").slug).to eq("pixel-pirates")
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
