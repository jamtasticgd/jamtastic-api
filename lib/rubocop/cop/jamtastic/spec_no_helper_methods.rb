# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Specs set up data with let, let! and before. Reusable helpers live in a module under
      # spec/support/. Methods of a test double built with Class.new, Module.new, Struct.new or
      # Data.define are fine.
      #
      # @example
      #   # bad
      #   describe "GET /teams" do
      #     def create_teams = create_list(:team, 2)
      #   end
      #
      #   # good
      #   describe "GET /teams" do
      #     let!(:teams) { create_list(:team, 2) }
      #   end
      class SpecNoHelperMethods < Base
        MSG = "Don't define helper methods in specs: use let/let!/before, or a module under spec/support/."
        DOUBLE_BUILDERS = [:new, :define].freeze

        def on_def(node)
          return if inside_class?(node) || inside_double?(node)

          add_offense(node)
        end
        alias on_defs on_def

        private

        def inside_class?(node)
          node.each_ancestor(:class, :module, :sclass).any?
        end

        def inside_double?(node)
          node.each_ancestor(:block).any? do |block|
            receiver = block.send_node.receiver
            receiver&.const_type? && DOUBLE_BUILDERS.include?(block.method_name)
          end
        end
      end
    end
  end
end
