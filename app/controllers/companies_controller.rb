# frozen_string_literal: true

class CompaniesController < ApplicationController
  before_action :require_account

  def create
    authorize Company

    result = Companies::Create.call(params: params.expect(company: [:name, :email, :facebook, :twitter, :url, :logo]))

    if result.success?
      render json: { company: CompanySerializer.render_as_hash(result.company) }, status: :created
    else
      render_failure(result)
    end
  end
end
