# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # A describe or context holds either contexts or examples, never both. The default case's
      # examples go in their own context next to the others.
      #
      # @example
      #   # bad
      #   describe "GET /teams" do
      #     it "lists the teams" do
      #     end
      #
      #     context "when not logged in" do
      #     end
      #   end
      #
      #   # good
      #   describe "GET /teams" do
      #     context "when logged in" do
      #       it "lists the teams" do
      #       end
      #     end
      #
      #     context "when not logged in" do
      #     end
      #   end
      class SpecContextsOrExamples < Base
        MSG = "Hold either contexts or examples here, not both: wrap these examples in a context of their own."
        GROUPS = [
          :describe, :context, :feature, :xdescribe, :xcontext, :xfeature, :fdescribe, :fcontext, :ffeature
        ].to_set.freeze
        EXAMPLES = [
          :it, :specify, :example, :scenario, :its,
          :xit, :xspecify, :xexample, :xscenario, :fit, :fspecify, :fexample, :fscenario
        ].to_set.freeze

        def on_block(node)
          return unless group?(node.send_node)

          calls = statements(node.body).filter_map { |statement| call_of(statement) }
          return unless calls.any? { |call| group?(call) } && calls.any? { |call| example?(call) }

          add_offense(node.send_node)
        end

        private

        def statements(body)
          return [] unless body

          body.begin_type? ? body.children : [body]
        end

        def call_of(statement)
          return statement.send_node if statement.block_type?

          statement if statement.send_type?
        end

        def group?(send_node)
          GROUPS.include?(send_node.method_name) && rspec_receiver?(send_node.receiver)
        end

        def example?(send_node)
          EXAMPLES.include?(send_node.method_name) && send_node.receiver.nil?
        end

        def rspec_receiver?(receiver)
          receiver.nil? || (receiver.const_type? && receiver.const_name == "RSpec")
        end
      end
    end
  end
end
