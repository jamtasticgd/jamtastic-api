# frozen_string_literal: true

require "rails_helper"

RSpec.describe TeamMemberPolicy do
  let_it_be(:owner) { create(:account) }
  let_it_be(:team) { create(:team, :with_event, :with_owner, owner:) }
  let_it_be(:member) { create(:account) }
  let_it_be(:membership) { create(:team_member, team:, account: member) }

  describe "#destroy?" do
    context "when the owner removes a member" do
      it "allows it" do
        expect(described_class.new(owner, membership).destroy?).to be(true)
      end
    end

    context "when the member removes themselves" do
      it "allows it" do
        expect(described_class.new(member, membership).destroy?).to be(true)
      end
    end

    context "when the owner removes their own membership" do
      it "denies it" do
        expect(described_class.new(owner, team.owner_membership).destroy?).to be(false)
      end
    end

    context "when nobody is logged in" do
      it "denies it" do
        expect(described_class.new(nil, membership).destroy?).to be(false)
      end
    end
  end

  describe "#approve?" do
    context "when the owner approves" do
      it "allows it" do
        expect(described_class.new(owner, membership).approve?).to be(true)
      end
    end

    context "when a member approves" do
      it "denies it" do
        expect(described_class.new(member, membership).approve?).to be(false)
      end
    end
  end
end
