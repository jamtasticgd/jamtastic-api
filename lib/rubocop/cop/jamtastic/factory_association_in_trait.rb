# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # A factory creates a related record only in a `with_<association>` trait, so a spec
      # builds just the records it asks for. Applies to the factory body and its transient block;
      # callbacks (`after(:create)`, `initialize_with`…) run code on purpose and aren't checked.
      #
      # @example
      #   # bad
      #   factory :competition_entry do
      #     team
      #     association :competition, :club
      #     club { association :club }
      #   end
      #
      #   # good
      #   factory :competition_entry do
      #     trait :with_team do
      #       team
      #     end
      #
      #     trait :with_competition do
      #       association :competition, :club
      #     end
      #   end
      class FactoryAssociationInTrait < Base
        MSG = "Create `%<name>s` in a `with_%<name>s` trait, not by default."
        FACTORY_METHODS = [
          :association, :create, :build, :build_stubbed, :create_list, :build_list, :create_pair, :build_pair
        ].freeze
        CREATING_METHODS = [:create!, :find_or_create_by, :find_or_create_by!].freeze
        DSL_METHODS = [
          :skip_create, :initialize_with, :to_create, :callback, :after, :before, :sequence, :traits_for_enum,
          :factory, :trait, :transient, :add_attribute
        ].freeze

        def on_block(node)
          return unless node.send_node.receiver.nil? && node.method_name == :factory

          factories = [node, *node.each_ancestor(:block).select { |block| factory_block?(block) }]
          check_body(node.body, factories.flat_map { |factory| trait_names(factory.body) })
        end
        alias on_numblock on_block

        private

        def factory_block?(block)
          block.send_node.receiver.nil? && block.method?(:factory)
        end

        def check_body(body, traits)
          statements(body).each do |statement|
            if statement.block_type? && statement.method?(:transient)
              check_body(statement.body, traits)
            else
              check_statement(statement, traits)
            end
          end
        end

        def check_statement(statement, traits)
          name = association_name(statement, traits)
          add_offense(statement, message: MSG % { name: }) if name
        end

        def association_name(statement, traits)
          if statement.block_type?
            statement.method_name if attribute?(statement.send_node) && creates_record?(statement.body)
          elsif statement.send_type? && statement.receiver.nil?
            send_association_name(statement, traits)
          end
        end

        def send_association_name(node, traits)
          return node.first_argument.value if node.method?(:association) && node.first_argument&.sym_type?

          return if traits.include?(node.method_name)

          node.method_name if attribute?(node)
        end

        def attribute?(send_node)
          return false if DSL_METHODS.include?(send_node.method_name)

          send_node.receiver.nil? && !send_node.arguments?
        end

        def creates_record?(body)
          return false unless body

          [body, *body.each_descendant(:send)].any? do |node|
            next false unless node.send_type?

            methods = factory_bot_call?(node) ? FACTORY_METHODS : CREATING_METHODS
            methods.include?(node.method_name)
          end
        end

        def factory_bot_call?(node)
          node.receiver.nil? || (node.receiver.const_type? && node.receiver.const_name == "FactoryBot")
        end

        def trait_names(body)
          statements(body).filter_map do |statement|
            next unless statement.block_type? && statement.method?(:trait)

            name = statement.send_node.first_argument
            name.value.to_sym if name&.sym_type? || name&.str_type?
          end
        end

        def statements(body)
          return [] unless body

          body.begin_type? ? body.children : [body]
        end
      end
    end
  end
end
