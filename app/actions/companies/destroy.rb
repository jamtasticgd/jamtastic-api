# frozen_string_literal: true

# Removes a company from the community's list of companies.
#
# @!attribute [r] company
#   @return [Company] the company to remove
#
# @example
#   result = Companies::Destroy.call(company:)
#   result.success? #=> true
#   result.company.destroyed? #=> true
module Companies
  class Destroy
    include ApplicationInteractor

    attributes :company

    def call
      company.destroy!

      success(company:)
    end
  end
end
