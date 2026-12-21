# frozen_string_literal: true

require "rails_helper"

RSpec.describe Teams::Create do
  let_it_be(:account) { create(:account) }

  describe ".call" do
    context "when the data is valid" do
      it "makes the account the team's approved owner" do
        result = described_class.call(account:, params: { name: "Pixel", description: "Jam",
                                                          approve_new_members: true, skills: ["code", "code"] })

        expect([result.team.owner, result.team.owner_membership.approved?, result.team.skills])
          .to eq([account, true, ["code"]])
      end
    end

    context "when the name is blank" do
      it "fails with the team's errors" do
        result = described_class.call(account:, params: { name: "", description: "Jam", approve_new_members: true })

        expect(result.record.errors).to be_of_kind(:name, :blank)
      end
    end
  end
end
