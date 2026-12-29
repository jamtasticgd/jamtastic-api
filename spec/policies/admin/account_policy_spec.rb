# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::AccountPolicy do
  let_it_be(:admin) { create(:account, :admin) }
  let_it_be(:account) { create(:account) }

  describe "#destroy?" do
    context "when an admin deletes an account" do
      it "allows it" do
        expect(described_class.new(admin, account).destroy?).to be(true)
      end
    end

    context "when an admin deletes an admin" do
      it "denies it" do
        expect(described_class.new(admin, admin).destroy?).to be(false)
      end
    end

    context "when an account that isn't admin deletes one" do
      it "denies it" do
        expect(described_class.new(account, create(:account)).destroy?).to be(false)
      end
    end
  end

  describe "Scope#resolve" do
    context "when an admin asks" do
      it "returns every account" do
        expect(described_class::Scope.new(admin, Account).resolve).to contain_exactly(admin, account)
      end
    end

    context "when an account that isn't admin asks" do
      it "returns nothing" do
        expect(described_class::Scope.new(account, Account).resolve).to be_empty
      end
    end

    context "when not logged in" do
      it "returns nothing" do
        expect(described_class::Scope.new(nil, Account).resolve).to be_empty
      end
    end
  end
end
