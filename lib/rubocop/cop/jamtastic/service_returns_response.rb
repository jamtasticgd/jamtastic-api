# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # A service's public entry points (`call`, `find`, `search`, `find_*`, `parse_*` and `*_urls`)
      # return an object from app/responses, built once from whatever the service got. They never
      # return nil, a boolean, or a bare Hash, Array or String, never hand-build an empty response
      # from an early return, and never send `new` to a constant in two places. Public predicates
      # (`something?`) are not allowed on a service either: the response answers the question.
      #
      # @example
      #   # bad
      #   def call
      #     return [] unless table
      #
      #     table.css("tr").map { |row| parse(row) }
      #   end
      #
      #   # bad
      #   def call
      #     return Results.new(rows: []) unless table
      #
      #     Results.new(rows: table.css("tr"))
      #   end
      #
      #   # bad
      #   def members_only?(document)
      #     document.css("p").any?
      #   end
      #
      #   # good
      #   def call
      #     CompetitionResults.new(standings: table&.css("tr")&.map { |row| parse(row) })
      #   end
      class ServiceReturnsResponse < Base
        include VisibilityHelp

        MSG = "Return a response object from app/responses here, not `%<value>s`."
        PREDICATE_MSG = "Public service methods return a response object, not a boolean. " \
                        "Move `%<name>s` onto the response."
        BUILD_ONCE_MSG = "Build the response once: compute its content first, then call `new` a single time."
        PROTOCOL_PREDICATES = [:respond_to_missing?, :eql?, :equal?].freeze
        BARE_CLASSES = [:Hash, :Array, :String, :Set, :Struct, :Object].freeze
        ENTRY_POINT_PATTERN = /\A(call|find|search|find_.+|parse_.+|.+_urls)\z/

        def on_def(node)
          return if node.method?(:initialize) || PROTOCOL_PREDICATES.include?(node.method_name)
          return unless public_method?(node)

          if node.method_name.to_s.end_with?("?")
            add_offense(node.loc.name, message: PREDICATE_MSG % { name: node.method_name })
          elsif ENTRY_POINT_PATTERN.match?(node.method_name.to_s)
            check_entry_point(node)
          end
        end
        alias on_defs on_def

        private

        def public_method?(node)
          node.defs_type? || node_visibility(node) == :public
        end

        def check_entry_point(node)
          results = results(node)
          results.each { |result| check_value(result) }
          constructors = results.select { |result| constructor?(result) }
          add_offense(constructors.last, message: BUILD_ONCE_MSG) if constructors.size > 1
        end

        def results(node)
          returned = []
          node.each_descendant(:return) do |return_node|
            next unless return_node.each_ancestor(:def, :defs).first == node

            returned << (return_node.children.one? ? return_node.children.first : return_node)
          end

          returned + flatten(last_expression(node.body))
        end

        def flatten(expression)
          case expression&.type
          when :begin, :kwbegin then flatten(expression.children.last)
          when :if, :case then expression.branches.flat_map { |branch| flatten(branch) }
          else [expression]
          end
        end

        def check_value(value)
          return if value.nil? || constructor?(value)

          if value.return_type?
            add_offense(value, message: MSG % { value: value.children.empty? ? "nil" : "an array" })
          elsif value.literal? || bare_constructor?(value)
            add_offense(value, message: MSG % { value: value.source })
          end
        end

        def constructor?(node)
          node.respond_to?(:send_type?) && node.send_type? && node.method?(:new) && response_constant?(node.receiver)
        end

        def bare_constructor?(node)
          node.send_type? && node.method?(:new) && node.receiver&.const_type? &&
            BARE_CLASSES.include?(node.receiver.short_name)
        end

        def response_constant?(receiver)
          receiver&.const_type? && BARE_CLASSES.none?(receiver.short_name)
        end

        def last_expression(body)
          body&.begin_type? ? body.children.last : body
        end
      end
    end
  end
end
