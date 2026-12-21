# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # An `it` only says what is expected. The condition goes in a `context "when ..."` around it.
      #
      # @example
      #   # bad
      #   it "redirects when not logged in" do
      #   end
      #
      #   # good
      #   context "when not logged in" do
      #     it "redirects to the login page" do
      #     end
      #   end
      class SpecItNoCondition < Base
        MSG = "Move the condition out of the `it` title into a `context \"when ...\"` and keep the expectation."
        CONDITION = /\b(when|if|unless|while|whenever)\b/i

        def on_send(node)
          return unless node.receiver.nil? && node.method?(:it)

          description = node.first_argument
          return unless description&.type?(:str, :dstr)
          return unless description.source.match?(CONDITION)

          add_offense(description)
        end
      end
    end
  end
end
