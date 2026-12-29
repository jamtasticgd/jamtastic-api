# frozen_string_literal: true

require "rails_helper"

RSpec.describe Companies::Destroy do
  describe ".call" do
    context "when the company exists" do
      it "deletes it" do
        company = create(:company)

        described_class.call(company:)

        expect(Company.exists?(company.id)).to be(false)
      end
    end
  end
end
