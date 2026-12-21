# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # A job that calls an action or service has to look at what came back, so a failure is logged
      # instead of vanishing: branch on `result.success?` (or `failure?`).
      #
      # @example
      #   # bad
      #   def perform(team)
      #     NormalizeAvatar.call(team:)
      #   end
      #
      #   # good
      #   def perform(team)
      #     result = NormalizeAvatar.call(team:)
      #     return if result.success?
      #
      #     Rails.logger.error("[NormalizeAvatarJob] Failed: #{result.error}")
      #   end
      class JobHandlesResult < Base
        MSG = "Check `success?` on the result of `%<call>s` and log the error when it fails."
        RESULT_CHECKS = [:success?, :failure?].freeze

        def on_class(node)
          calls = node.each_descendant(:send).select { |send| send.method?(:call) && send.receiver&.const_type? }
          return if calls.empty?
          return if node.each_descendant(:send).any? { |send| RESULT_CHECKS.include?(send.method_name) }

          call = calls.first
          add_offense(call, message: MSG % { call: call.receiver.const_name })
        end
      end
    end
  end
end
