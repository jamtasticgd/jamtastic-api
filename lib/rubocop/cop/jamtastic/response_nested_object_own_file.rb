# frozen_string_literal: true

require "active_support/core_ext/string/inflections"

module RuboCop
  module Cop
    module Jamtastic
      # A response file defines one object. A value object that belongs to a response is namespaced
      # under it and lives in its own file, in a folder named after the response, so
      # `PoolTable::Row` is in app/responses/pool_table/row.rb. A constant defined inside a
      # `Data.define` block is flagged too: it lands on the top level, not under the response.
      # Names are compared by their file path, so an acronym namespace such as `ItchIO` matches
      # app/responses/itch_io/.
      #
      # @example
      #   # bad (app/responses/pool_table.rb)
      #   class PoolTable
      #     Row = Data.define(:entry, :rank)
      #   end
      #
      #   # good (app/responses/pool_table/row.rb)
      #   class PoolTable
      #     Row = Data.define(:entry, :rank)
      #   end
      class ResponseNestedObjectOwnFile < Base
        MSG = "Move `%<name>s` to its own file, %<path>s."
        ROOT = "app/responses/"
        FILE_PATTERN = %r{app/responses/(.+)\.rb\z}

        def_node_matcher :object_definition?, <<~PATTERN
          {
            (send (const {nil? cbase} {:Data :Struct :Class :Module}) {:define :new} ...)
            (block (send (const {nil? cbase} {:Data :Struct :Class :Module}) {:define :new} ...) ...)
          }
        PATTERN

        def on_casgn(node)
          return unless node.expression && object_definition?(node.expression)

          check(node, qualified_name(node))
        end

        def on_class(node)
          check(node, qualified_name(node))
        end
        alias on_module on_class

        private

        def check(node, name)
          path = name.underscore
          return if file_path.nil? || path == file_path || file_path.start_with?("#{path}/")

          add_offense(node, message: MSG % { name:, path: "#{ROOT}#{name.underscore}.rb" })
        end

        def qualified_name(node)
          enclosing = node.each_ancestor(:class, :module, :casgn).map { |ancestor| own_name(ancestor) }
          [*enclosing.reverse, own_name(node)].join("::")
        end

        def own_name(node)
          return node.identifier.const_name if node.class_type? || node.module_type?

          [node.namespace&.const_name, node.name].compact.join("::")
        end

        def file_path
          return @file_path if defined?(@file_path)

          @file_path = processed_source.file_path.to_s[FILE_PATTERN, 1]
        end
      end
    end
  end
end
