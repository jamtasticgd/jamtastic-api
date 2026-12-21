# frozen_string_literal: true

# Base concern for "flows": actions that run a fixed sequence of other
# actions (via `Interactor::Organizer`) inside a single shared
# {Interactor::Context}.
#
# Each step passed to `organize` runs in order and shares the same
# context, so a later step can read attributes set by an earlier step's
# `success`. If any step fails, the organizer halts and rolls back the
# steps that already ran, in reverse order, by calling `rollback` on them
# when they define it. `transactional` also wraps the whole flow in a
# database transaction.
#
# @example Defining a flow
#   module Accounts
#     class UpdateFlow
#       include ApplicationOrganizer
#
#       transactional
#
#       organize(Accounts::Update, Accounts::UpdateSkills)
#     end
#   end
#
# @example Calling a flow
#   result = Accounts::UpdateFlow.call(account: current_account, params: account_params, skills: ["code"])
#   result.success? #=> true
#   result.account #=> #<Account ...>
module ApplicationOrganizer
  extend ActiveSupport::Concern

  included do
    include Interactor::Organizer
  end

  class_methods do
    # Wraps the whole flow in a database transaction, so a failing step
    # (via `fail!`) also discards what earlier steps saved.
    def transactional
      around do |interactor|
        ActiveRecord::Base.transaction { interactor.call }
      end
    end
  end
end
