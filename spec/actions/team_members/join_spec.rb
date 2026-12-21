# frozen_string_literal: true

require "rails_helper"

RSpec.describe TeamMembers::Join do
  let_it_be(:account) { create(:account) }

  describe ".call" do
    context "when the team approves new members" do
      it "creates a pending membership" do
        result = described_class.call(team: create(:team, :with_event, :approving_members), account:)

        expect([result.team_member.member?, result.team_member.approved?]).to eq([true, false])
      end
    end

    context "when the team takes anyone" do
      it "creates an approved membership" do
        result = described_class.call(team: create(:team, :with_event), account:)

        expect(result.team_member.approved?).to be(true)
      end
    end

    context "when the account is already in the team" do
      it "fails" do
        team = create(:team, :with_event)
        create(:team_member, :pending, team:, account:)

        expect(described_class.call(team:, account:).error).to eq("Você já faz parte deste time.")
      end
    end

    context "when the team is closed" do
      it "fails without creating a membership" do
        team = create(:team, :with_event, :closed)

        expect(described_class.call(team:, account:).error)
          .to eq("Este time está fechado e não aceita novos membros.")
      end
    end

    context "when the team's jam has ended" do
      it "fails without creating a membership" do
        team = create(:team, event: create(:event, :past))
        result = described_class.call(team:, account:)

        expect([result.error, team.team_members.count])
          .to eq(["Esta jam já terminou e não aceita novos membros.", 0])
      end
    end
  end
end
