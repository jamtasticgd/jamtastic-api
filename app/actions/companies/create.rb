# frozen_string_literal: true

# Adds a company to the community's list of companies.
#
# @!attribute [r] params
#   @return [Hash] `name` (required), `email`, `facebook`, `twitter`, `url` and `logo`
#
# @example
#   result = Companies::Create.call(params: { name: "Indie Studio" })
#   result.success? #=> true
#   result.company.persisted? #=> true
module Companies
  class Create
    include ApplicationInteractor

    attributes :params

    def call
      company = Company.new(params)
      fail!(record: company) unless company.save

      success(company:)
    end
  end
end
