# frozen_string_literal: true

require "rails_helper"

RSpec.describe Teams::Create do
  let_it_be(:account) { create(:account) }
  let_it_be(:event) { create(:event) }

  describe ".call" do
    context "when the data is valid" do
      it "makes the account the team's approved owner" do
        result = described_class.call(account:, event:, params: { name: "Pixel", description: "Jam",
                                                                  approve_new_members: true, skills: ["code", "code"] })

        expect([result.team.owner, result.team.owner_membership.approved?, result.team.skills, result.team.event])
          .to eq([account, true, ["code"], event])
      end
    end

    context "when the event has not started yet" do
      it "creates the team" do
        result = described_class.call(account:, event: create(:event, :upcoming),
                                      params: { name: "Pixel", description: "Jam", approve_new_members: true })

        expect(result.success?).to be(true)
      end
    end

    context "when the event has ended" do
      it "fails with a message" do
        result = described_class.call(account:, event: create(:event, :past),
                                      params: { name: "Pixel", description: "Jam", approve_new_members: true })

        expect(result.error).to eq("Esta jam já terminou e não aceita novos times.")
      end
    end

    context "when there is no event" do
      it "fails with the team's errors" do
        result = described_class.call(account:, event: nil,
                                      params: { name: "Pixel", description: "Jam", approve_new_members: true })

        expect(result.record.errors).to be_of_kind(:event, :blank)
      end
    end

    context "when the name is blank" do
      it "fails with the team's errors" do
        result = described_class.call(account:, event:,
                                      params: { name: "", description: "Jam", approve_new_members: true })

        expect(result.record.errors).to be_of_kind(:name, :blank)
      end
    end
  end
end
