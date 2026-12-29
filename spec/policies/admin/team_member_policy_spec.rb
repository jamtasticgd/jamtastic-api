# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::TeamMemberPolicy do
  let_it_be(:admin) { create(:account, :admin) }
  let_it_be(:team) { create(:team, :with_event, :with_owner) }
  let_it_be(:membership) { create(:team_member, team:, account: create(:account)) }

  describe "#destroy?" do
    context "when an admin removes a member" do
      it "allows it" do
        expect(described_class.new(admin, membership).destroy?).to be(true)
      end
    end

    context "when an admin removes the owner" do
      it "denies it" do
        expect(described_class.new(admin, team.owner_membership).destroy?).to be(false)
      end
    end

    context "when the team owner removes a member" do
      it "denies it" do
        expect(described_class.new(team.owner, membership).destroy?).to be(false)
      end
    end
  end
end
