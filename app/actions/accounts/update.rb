# frozen_string_literal: true

# Changes an account's profile fields (name and Telegram handle).
#
# @!attribute [r] account
#   @return [Account] the account to change
# @!attribute [r] params
#   @return [Hash] `name` and/or `telegram`
#
# @example
#   result = Accounts::Update.call(account: current_account, params: { name: "Ana" })
#   result.success? #=> true
#   result.account.name #=> "Ana"
module Accounts
  class Update
    include ApplicationInteractor

    attributes :account, :params

    def call
      fail!(record: account) unless account.update(params.slice(:name, :telegram))

      success(account:)
    end
  end
end
