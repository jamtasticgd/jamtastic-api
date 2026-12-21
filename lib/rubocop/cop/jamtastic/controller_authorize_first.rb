# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Controller actions authorize before they raise, render or redirect, so a request that is
      # not allowed never gets a different answer (a 404, a redirect) than a denial.
      #
      # Only public actions with a top-level `authorize` call are checked; the statements before
      # that call must not contain `raise`, `render` or `redirect_to`.
      #
      # @example
      #   # bad
      #   def index
      #     raise ActiveRecord::RecordNotFound unless valid?
      #     authorize :ranking
      #   end
      #
      #   # good
      #   def index
      #     authorize :ranking
      #     raise ActiveRecord::RecordNotFound unless valid?
      #   end
      class ControllerAuthorizeFirst < Base
        MSG = "Call `authorize` before `%<call>s`."
        EXITS = [:raise, :redirect_to, :render].freeze

        def on_def(node)
          return unless public_method?(node)

          statements = body_statements(node)
          index = statements.index { |statement| authorizes?(statement) }
          return if index.nil?

          statements.first(index).each { |statement| flag_exits(statement) }
        end

        private

        def public_method?(node)
          parent = node.parent
          return false unless parent

          siblings = parent.begin_type? ? parent.children : [node]
          marker = siblings.take_while { |sibling| !sibling.equal?(node) }
            .rfind { |sibling| sibling.send_type? && sibling.bare_access_modifier? }
          marker.nil? || marker.method?(:public)
        end

        def body_statements(node)
          body = node.body
          return [] unless body

          body.begin_type? ? body.children : [body]
        end

        def authorizes?(statement)
          statement.send_type? && statement.method?(:authorize) && statement.receiver.nil?
        end

        def flag_exits(statement)
          statement.each_node(:send) do |exit_node|
            next unless exit_node.receiver.nil? && EXITS.include?(exit_node.method_name)

            add_offense(exit_node, message: MSG % { call: exit_node.method_name })
          end
        end
      end
    end
  end
end
