# frozen_string_literal: true

require "rails_helper"

RSpec.describe TeamMembers::Approve do
  let_it_be(:team) { create(:team, :with_event) }

  describe ".call" do
    context "when the membership is pending" do
      it "approves it" do
        team_member = create(:team_member, :pending, team:, account: create(:account))

        expect(described_class.call(team_member:).team_member.approved?).to be(true)
      end
    end

    context "when the membership is already approved" do
      it "fails" do
        team_member = create(:team_member, team:, account: create(:account))

        expect(described_class.call(team_member:).error).to eq("Este membro já foi aprovado.")
      end
    end

    context "when the team's jam has ended" do
      it "fails and leaves the membership pending" do
        team_member = create(:team_member, :pending, team: create(:team, event: create(:event, :past)),
                                                     account: create(:account))
        result = described_class.call(team_member:)

        expect([result.error, team_member.reload.approved?])
          .to eq(["Esta jam já terminou e não aceita novos membros.", false])
      end
    end
  end
end
