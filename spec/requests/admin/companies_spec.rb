# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin companies" do
  let_it_be(:admin) { create(:account, :admin) }
  let_it_be(:company) { create(:company, name: "Indie Studio") }

  describe "GET /admin/companies" do
    context "when an admin lists them" do
      before { create(:company, name: "AAA Studio") }

      it "returns them by name" do
        headers = login_as(admin)

        get "/admin/companies", headers: headers

        expect(response.parsed_body["companies"].pluck("name")).to eq(["AAA Studio", "Indie Studio"])
      end
    end

    context "when an account that isn't admin lists them" do
      it "returns forbidden" do
        headers = login_as(create(:account))

        get "/admin/companies", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "DELETE /admin/companies/:id" do
    context "when an admin deletes one" do
      it "deletes the company" do
        headers = login_as(admin)

        delete "/admin/companies/#{company.id}", headers: headers

        expect(Company.exists?(company.id)).to be(false)
      end
    end

    context "when an account that isn't admin deletes one" do
      it "keeps the company" do
        headers = login_as(create(:account))

        delete "/admin/companies/#{company.id}", headers: headers

        expect(Company.exists?(company.id)).to be(true)
      end
    end
  end
end
