# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Models don't enqueue jobs from callbacks: a save through any path would hide the side
      # effect. Enqueue from the action or controller that saves the record.
      #
      # @example
      #   # bad
      #   after_commit :geocode_later, on: :create
      #
      #   def geocode_later
      #     GeocodeJob.perform_later(self)
      #   end
      #
      #   # good
      #   # Clubs::Save enqueues the job once the club is saved
      class ModelCallbackNoJobs < Base
        MSG = "Don't enqueue jobs from model callbacks: enqueue them where the record is saved."
        CALLBACK = /\A(before|after|around)_(validation|save|create|update|destroy|commit|rollback|\w+_commit)\z/

        def on_send(node)
          return unless node.method_name.match?(CALLBACK)

          callback_bodies(node).each do |body|
            enqueue = enqueue_in(body)
            add_offense(enqueue) if enqueue
          end
        end

        private

        def callback_bodies(node)
          bodies = node.arguments.flat_map do |argument|
            argument.sym_type? ? method_bodies(node, argument.value) : [argument]
          end
          bodies << node.block_node if node.block_node
          bodies
        end

        def method_bodies(node, name)
          klass = node.each_ancestor(:class).first
          return [] unless klass

          klass.each_descendant(:def).select { |definition| definition.method?(name) }
        end

        def enqueue_in(body)
          body.each_node(:send, :const).find do |candidate|
            if candidate.const_type?
              candidate.short_name.to_s.end_with?("Job")
            else
              candidate.method_name.to_s.end_with?("_later")
            end
          end
        end
      end
    end
  end
end
