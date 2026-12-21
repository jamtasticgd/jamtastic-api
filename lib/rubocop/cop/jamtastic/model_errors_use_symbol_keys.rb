# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Model errors are translated: pass a symbol key and write the message under
      # `activerecord.errors.models.<model>.attributes.<attribute>.<key>` in the locale file.
      #
      # @example
      #   # bad
      #   errors.add(:end_on, "deve ser igual ou posterior à data de início")
      #
      #   # good
      #   errors.add(:end_on, :before_start_on)
      class ModelErrorsUseSymbolKeys < Base
        MSG = "Use a symbol key translated under `activerecord.errors.models`, not a string message."
        RESTRICT_ON_SEND = [:add].freeze

        def on_send(node)
          return unless node.receiver&.send_type? && node.receiver.method?(:errors)

          message = node.arguments[1]
          add_offense(message) if message&.type?(:str, :dstr)
        end
      end
    end
  end
end
