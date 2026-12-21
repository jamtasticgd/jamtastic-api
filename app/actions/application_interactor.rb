# frozen_string_literal: true

# Base concern for all "actions" (service objects) under `app/actions/**`.
#
# Actions wrap the `interactor` gem: inputs are passed as keyword arguments
# to `.call`, which builds an {Interactor::Context} from them; the action
# reads them back through reader methods declared with {ClassMethods#attributes},
# does its work in {#call}, and reports the outcome with {#success} or
# `fail!`. Multi-step "flows" that chain several actions together use
# {ApplicationOrganizer} instead.
#
# @example Defining an action
#   module TeamMembers
#     class Approve
#       include ApplicationInteractor
#
#       attributes :team_member
#
#       def call
#         fail!(error: t(".already_approved")) if team_member.approved?
#
#         team_member.update!(approved: true)
#         success(team_member:)
#       end
#     end
#   end
#
# @example Calling an action
#   result = TeamMembers::Approve.call(team_member:)
#   result.success? #=> true
#   result.team_member #=> #<TeamMember ...>
module ApplicationInteractor
  extend ActiveSupport::Concern

  included do
    include Interactor
    include Translatable

    delegate :fail!, to: :context

    # Merges the given data into the interactor's context and marks it a
    # success.
    #
    # @param data [Hash] key/value pairs to expose on the result
    #   (e.g. `{ team: team }`)
    # @return [void]
    def success(data = {})
      data.each { |key, value| context[key] = value }
    end
  end

  class_methods do
    # Declares which {Interactor::Context} keys this action reads, exposing
    # each one as an instance-level reader method delegated to `context`.
    #
    # @param names [Array<Symbol>] context keys to expose as readers
    #   (e.g. `attributes :account, :team`)
    # @return [void]
    def attributes(*)
      delegate(*, to: :context)
    end
  end
end
