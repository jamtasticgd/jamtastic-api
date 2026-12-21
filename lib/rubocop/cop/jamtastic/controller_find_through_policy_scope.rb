# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Controllers load records through Pundit's policy scope, then authorize them.
      #
      # @example
      #   # bad
      #   team = Team.find(params.expect(:id))
      #
      #   rankings = Ranking.includes(:federation).where(season: year)
      #
      #   # good
      #   team = policy_scope(Team).find(params.expect(:id))
      #   authorize team
      #   rankings = policy_scope(Ranking).includes(:federation).where(season: year)
      #
      # Legit option lists and filters that are merged into an already scoped relation are allowed
      # in `.rubocop.yml`: `AllowedCalls` holds `path/to/controller.rb:Model.method` entries and
      # `QueryAllowedPaths` holds path prefixes (the admin namespace, authorized by its base
      # controller) where query methods other than `find*` are not flagged. Dictionaries
      # (`app/dictionaries/`) are static lists, not records, so lookups on them are not flagged.
      class ControllerFindThroughPolicyScope < Base
        MSG = "Load records through `policy_scope(%<model>s).%<method>s(...)` and authorize them, " \
              "not `%<model>s.%<method>s`."
        MSG_QUERY = "Query through `policy_scope(%<model>s)`, not `%<model>s.%<method>s`."
        FIND_METHODS = [:find, :find_by, :find_by!, :find_sole_by].freeze
        QUERY_METHODS = [:all, :where, :includes, :preload, :eager_load, :joins, :order].freeze
        RESTRICT_ON_SEND = [*FIND_METHODS, *QUERY_METHODS].freeze
        DICTIONARIES_PATH = File.expand_path("../../../../app/dictionaries", __dir__)

        def on_send(node)
          receiver = node.receiver
          return unless receiver&.const_type?

          find = FIND_METHODS.include?(node.method_name)
          return if !find && query_allowed_path?
          return if allowed_call?(receiver, node)

          message = find ? MSG : MSG_QUERY
          add_offense(node, message: message % { model: receiver.const_name, method: node.method_name })
        end

        private

        def dictionary?(receiver)
          file_name = receiver.const_name.gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase
          File.exist?(File.join(DICTIONARIES_PATH, "#{file_name}.rb"))
        end

        def query_allowed_path?
          Array(cop_config["QueryAllowedPaths"]).any? { |path| processed_source.file_path.include?(path) }
        end

        def allowed_call?(receiver, node)
          return true if dictionary?(receiver)

          Array(cop_config["AllowedCalls"]).any? do |entry|
            path, call = entry.split(":", 2)
            processed_source.file_path.end_with?(path) && call == "#{receiver.const_name}.#{node.method_name}"
          end
        end
      end
    end
  end
end
