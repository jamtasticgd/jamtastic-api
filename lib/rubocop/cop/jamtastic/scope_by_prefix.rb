# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # A scope that filters by a related record is named `by_<thing>`, never `of_<thing>`.
      #
      # @example
      #   # bad
      #   scope :of_clubs, ->(club_ids) { where(club_id: club_ids) }
      #
      #   # good
      #   scope :by_clubs, ->(club_ids) { where(club_id: club_ids) }
      class ScopeByPrefix < Base
        MSG = "Name the scope `%<preferred>s`, not `%<name>s`."
        RESTRICT_ON_SEND = [:scope].freeze

        # @!method scope_name(node)
        def_node_matcher :scope_name, <<~PATTERN
          (send nil? :scope ${sym str} ...)
        PATTERN

        def on_send(node)
          name = scope_name(node)
          return unless name&.value&.start_with?("of_")

          preferred = name.value.to_s.sub(/\Aof_/, "by_")
          add_offense(name, message: MSG % { name: name.value, preferred: })
        end
      end
    end
  end
end
