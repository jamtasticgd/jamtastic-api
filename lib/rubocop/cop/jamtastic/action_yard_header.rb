# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Every action documents its inputs in a YARD header: an `@!attribute [r] name` per declared
      # `attributes :name` and an `@example`. Declared attributes the body never reads are dropped.
      # Organizers and flows declare no attributes and are not checked.
      #
      # @example
      #   # bad
      #   # Ends a club membership.
      #   class Deactivate
      #     attributes :club_membership, :unused
      #   end
      #
      #   # good
      #   # Ends a club membership.
      #   #
      #   # @!attribute [r] club_membership
      #   #   @return [ClubMembership]
      #   #
      #   # @example
      #   #   Deactivate.call(club_membership: club_membership)
      #   class Deactivate
      #     attributes :club_membership
      #   end
      class ActionYardHeader < Base
        MSG_ATTRIBUTE = "Document `%<name>s` in the YARD header with `@!attribute [r] %<name>s`."
        MSG_EXAMPLE = "Add an `@example` to the YARD header."
        MSG_UNUSED = "`%<name>s` is declared in `attributes` but never used."

        def on_class(node)
          declaration = attributes_declaration(node)
          return unless declaration

          names = declaration.arguments.select(&:sym_type?).map(&:value)
          header = header_comments(node)

          add_offense(node.loc.keyword, message: MSG_EXAMPLE) unless header.include?("@example")

          names.each { |name| check_attribute(node, declaration, header, name) }
        end

        private

        def check_attribute(klass, declaration, header, name)
          unless header.match?(/@!attribute \[r\] #{Regexp.escape(name)}\b/)
            add_offense(declaration, message: MSG_ATTRIBUTE % { name: })
          end
          return if used?(klass, declaration, name)

          add_offense(declaration, message: MSG_UNUSED % { name: })
        end

        def attributes_declaration(node)
          return unless node.body

          statements = node.body.begin_type? ? node.body.children : [node.body]
          statements.find { |child| child.send_type? && child.receiver.nil? && child.method?(:attributes) }
        end

        def used?(klass, declaration, name)
          klass.each_descendant(:send, :lvar, :sym).any? do |candidate|
            next false if candidate.equal?(declaration)

            reads?(candidate, name)
          end
        end

        def reads?(candidate, name)
          case candidate.type
          when :sym then delegated_to?(candidate, name)
          when :lvar then candidate.children.first == name
          else candidate.method?(name)
          end
        end

        def delegated_to?(sym, name)
          pair = sym.parent
          pair.pair_type? && pair.key.sym_type? && pair.key.value == :to && sym.value == name
        end

        def header_comments(node)
          line = node.first_line
          processed_source.comments
            .select { |comment| comment.loc.line < line }
            .map(&:text)
            .join("\n")
        end
      end
    end
  end
end
