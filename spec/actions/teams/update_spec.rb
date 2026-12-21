# frozen_string_literal: true

require "rails_helper"

RSpec.describe Teams::Update do
  let_it_be(:team, refind: true) do
    create(:team, :with_event).tap do |team|
      create(:needed_skill, team:, skill: "code")
    end
  end

  describe ".call" do
    context "when skills are given" do
      it "replaces them" do
        described_class.call(team:, params: { skills: ["art"] })

        expect(team.needed_skills.reload.map(&:skill)).to eq(["art"])
      end
    end

    context "when skills aren't given" do
      it "keeps them" do
        described_class.call(team:, params: { name: "Renamed" })

        expect([team.reload.name, team.needed_skills.map(&:skill)]).to eq(["Renamed", ["code"]])
      end
    end
  end
end
