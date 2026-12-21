# frozen_string_literal: true

require "active_support/core_ext/string/inflections"

module RuboCop
  module Cop
    module Jamtastic
      # A job's `perform` takes one record (or one URL, id, ...), never a list: an enqueuer fans out
      # with `ActiveJob.perform_all_later`, one job per record, so each one retries and fails alone.
      #
      # @example
      #   # bad
      #   def perform(competitions)
      #   def perform(competition_ids)
      #
      #   # good
      #   def perform(competition)
      class JobPerformsSingleRecord < Base
        MSG = "`perform` takes one record, not `%<name>s`: enqueue one job per record with `perform_all_later`."

        def on_def(node)
          return unless node.method?(:perform)

          node.arguments.each do |argument|
            name = argument.name.to_s
            next if argument.restarg_type? || allowed?(name)
            next if name.singularize == name

            add_offense(argument, message: MSG % { name: })
          end
        end

        private

        def allowed?(name)
          Array(cop_config["AllowedArguments"]).include?(name)
        end
      end
    end
  end
end
