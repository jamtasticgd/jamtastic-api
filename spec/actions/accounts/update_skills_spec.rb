# frozen_string_literal: true

require "rails_helper"

RSpec.describe Accounts::UpdateSkills do
  let_it_be(:account, refind: true) { create(:account).tap { |account| create(:known_skill, account:, skill: "code") } }

  describe ".call" do
    context "when skills are given" do
      it "replaces the account's skills" do
        result = described_class.call(account:, skills: ["art", "art", "audio"])

        expect(result.account.known_skills.reload.map(&:skill)).to contain_exactly("art", "audio")
      end
    end

    context "when skills are nil" do
      it "keeps the account's skills" do
        described_class.call(account:, skills: nil)

        expect(account.known_skills.reload.map(&:skill)).to eq(["code"])
      end
    end

    context "when a skill doesn't exist" do
      it "fails and keeps the account's skills" do
        result = described_class.call(account:, skills: ["nope"])

        expect([result.success?, account.known_skills.reload.map(&:skill)]).to eq([false, ["code"]])
      end
    end
  end
end
