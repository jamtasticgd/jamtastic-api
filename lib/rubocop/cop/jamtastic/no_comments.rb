# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Views, components, services and specs carry no comments: the code, and for specs the
      # Arrange/Act/Assert order, should speak for itself. Magic comments and RuboCop directives are fine.
      #
      # @example
      #   # bad
      #   def view_template
      #     # Render the header
      #     Heading { "Clubes" }
      #   end
      #
      #   # good
      #   def view_template
      #     Heading { "Clubes" }
      #   end
      class NoComments < Base
        MSG = "Don't comment views, components, services or specs: make the code speak for itself."
        DIRECTIVE = /\A#\s*(frozen_string_literal|rubocop:|encoding:)/

        def on_new_investigation
          processed_source.comments.each do |comment|
            next if comment.text.match?(DIRECTIVE)

            add_offense(comment)
          end
        end
      end
    end
  end
end
