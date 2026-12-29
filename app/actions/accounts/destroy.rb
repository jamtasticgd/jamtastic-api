# frozen_string_literal: true

# Deletes an account with its skills, memberships and login keys, and the teams it owns, so no team is
# left without an owner.
#
# @!attribute [r] account
#   @return [Account] the account to delete
#
# @example
#   result = Accounts::Destroy.call(account:)
#   result.success? #=> true
#   result.account.destroyed? #=> true
module Accounts
  class Destroy
    include ApplicationInteractor

    attributes :account

    def call
      ActiveRecord::Base.transaction do
        Team.by_owner(account).includes(:needed_skills, :team_members).find_each(&:destroy!)
        account.destroy!
      end

      success(account:)
    end
  end
end
