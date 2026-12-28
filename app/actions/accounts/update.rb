# frozen_string_literal: true

# Changes an account's profile fields (name, Telegram handle and language).
#
# @!attribute [r] account
#   @return [Account] the account to change
# @!attribute [r] params
#   @return [Hash] any of `name`, `telegram` and `language` (an id from {Language})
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
      fail!(record: account) unless account.update(params.slice(:name, :telegram, :language))

      success(account:)
    end
  end
end
