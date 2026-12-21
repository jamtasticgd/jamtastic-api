# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Deletes go through the model, so callbacks and dependent associations run. This covers
      # what Rails/SkipsModelValidations leaves out (it already flags update_all, insert_all,
      # upsert_all, update_column and update_columns).
      #
      # @example
      #   # bad
      #   account.push_subscriptions.delete_all
      #   has_many :notifications, dependent: :delete_all
      #
      #   # good
      #   account.push_subscriptions.destroy_all
      #   has_many :notifications, dependent: :destroy
      class NoBulkDeletes < Base
        MSG = "Use `%<preferred>s` so callbacks run, not `%<method>s`."
        DEPENDENT_MSG = "Use `dependent: :destroy` so callbacks run, not `dependent: %<value>s`."
        PREFERRED = { delete_all: :destroy_all, delete_by: :destroy_by }.freeze
        RESTRICT_ON_SEND = [*PREFERRED.keys, :has_many, :has_one].freeze

        # @!method dependent_delete(node)
        def_node_matcher :dependent_delete, <<~PATTERN
          (send nil? {:has_many :has_one} ... (hash <(pair (sym :dependent) $(sym {:delete :delete_all})) ...>))
        PATTERN

        def on_send(node)
          if PREFERRED.key?(node.method_name)
            return if node.receiver.nil?

            add_offense(node, message: MSG % { method: node.method_name, preferred: PREFERRED[node.method_name] })
          elsif (value = dependent_delete(node))
            add_offense(value, message: DEPENDENT_MSG % { value: value.source })
          end
        end
      end
    end
  end
end
