# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Orders are built with Arel, not SQL strings.
      #
      # @example
      #   # bad
      #   club_memberships.order(Arel.sql("started_on DESC NULLS LAST"))
      #   bouts.order("competitions.start_on DESC")
      #
      #   # good
      #   club_memberships.order(ClubMembership.arel_table[:started_on].desc.nulls_last)
      #   bouts.order(Competition.arel_table[:start_on].desc)
      class NoRawSqlOrdering < Base
        MSG_AREL_SQL = "Build the expression with Arel (`Model.arel_table[:column]`), not `Arel.sql`."
        MSG_STRING = "Order with a symbol or an Arel node (`Model.arel_table[:column].desc`), not a SQL string."
        RESTRICT_ON_SEND = [:sql, :order, :reorder].freeze

        def on_send(node)
          if node.method?(:sql)
            add_offense(node, message: MSG_AREL_SQL) if node.receiver&.const_name == "Arel"
          else
            node.arguments.select { |argument| argument.type?(:str, :dstr) }.each do |argument|
              add_offense(argument, message: MSG_STRING)
            end
          end
        end
      end
    end
  end
end
