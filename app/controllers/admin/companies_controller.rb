# frozen_string_literal: true

module Admin
  class CompaniesController < ApplicationController
    def index
      authorize [:admin, Company]

      companies = policy_scope([:admin, Company]).order(:name)

      render json: { companies: CompanySerializer.render_as_hash(companies) }
    end

    def destroy
      company = policy_scope([:admin, Company]).find(params.expect(:id))
      authorize [:admin, company]

      Companies::Destroy.call(company:)

      head :no_content
    end
  end
end
