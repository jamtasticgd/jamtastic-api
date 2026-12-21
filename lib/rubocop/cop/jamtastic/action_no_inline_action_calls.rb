# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Actions use services, jobs and models, never other actions. Make the downstream action
      # accept one or many inputs and chain both in an ApplicationOrganizer flow.
      #
      # @example
      #   # bad
      #   def call
      #     rankings.each { |ranking| Positions::UpdateRank.call(ranking:) }
      #   end
      #
      #   # good
      #   class UpdateRankingsFlow
      #     include ApplicationOrganizer
      #     organize UpsertRankings, Positions::UpdateRank
      #   end
      class ActionNoInlineActionCalls < Base
        MSG = "Don't call the `%<action>s` action from another action: chain them in an ApplicationOrganizer flow."
        RESTRICT_ON_SEND = [:call, :call!].freeze

        def on_send(node)
          receiver = node.receiver
          return unless receiver&.const_type?

          name = receiver.const_name
          return unless action?(name)

          add_offense(node, message: MSG % { action: name })
        end

        private

        def action?(name)
          path = name.delete_prefix("::")
            .gsub("::", "/")
            .gsub(/([A-Z\d]+)([A-Z][a-z])/, '\1_\2')
            .gsub(/([a-z\d])([A-Z])/, '\1_\2')
            .downcase

          File.exist?(File.join(actions_root, "#{path}.rb"))
        end

        def actions_root
          File.join(config.base_dir_for_path_parameters, "app", "actions")
        end
      end
    end
  end
end
