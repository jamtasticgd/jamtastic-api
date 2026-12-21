# frozen_string_literal: true

module RuboCop
  module Cop
    module Jamtastic
      # Text a person reads (page copy, labels, flash and error messages, notification titles) lives in
      # `config/locales/`, never in Ruby. Views, components, actions and services look it up with the lazy
      # `t(".key")` from `Translatable`, which resolves against the file's own path
      # (`app/views/clubs/index.rb` -> `views.clubs.index.key`).
      #
      # A literal counts as text when it reads as a sentence (a capitalised or accented word followed by
      # another word), or when it sits where Phlex renders it (block body, `plain`, `title:`, `label:`, ...).
      #
      # @example
      #   # bad
      #   Heading(level: 1) { "Clubes perto de você" }
      #   fail!(error: "Combate não encontrado.")
      #
      #   # good
      #   Heading(level: 1) { t(".title") }
      #   fail!(error: t(".bout_not_found"))
      class NoHardcodedText < Base
        MSG = "Move this text to `config/locales/` and look it up with `t(\".key\")`."

        TEXT_KEYS = [
          :title, :description, :label, :placeholder, :alt, :aria_label, :text, :message, :error, :notice,
          :alert, :hint, :header, :subtitle, :caption, :heading, :body, :prompt, :confirm, :tooltip, :legend,
          :summary
        ].freeze
        NON_TEXT_KEYS = [
          :class, :id, :href, :src, :type, :name, :value, :data, :action, :method, :rel, :target, :role,
          :style, :for, :autocomplete, :inputmode, :icon, :variant, :size, :key, :path, :format, :controller,
          :param, :params, :url, :pattern, :accept, :min, :max, :step
        ].freeze
        IGNORED_CALLS = [
          :t, :translate, :raise, :fail, :logger, :info, :warn, :error, :debug, :fatal, :log_skip,
          :log_failure, :require, :require_relative, :include?, :start_with?, :end_with?, :match?, :css, :at,
          :xpath, :at_css, :at_xpath, :dig, :fetch, :key?, :send, :public_send, :respond_to?, :const_get
        ].freeze
        BLOCK_METHODS_WITHOUT_TEXT = [
          :map, :flat_map, :filter_map, :each, :each_with_index, :select, :reject, :find, :detect, :any?,
          :all?, :none?, :sort_by, :group_by, :sum, :count, :tap, :then, :lambda, :proc, :define_method,
          :times, :with_index, :each_with_object
        ].freeze
        PLAIN_CALLS = [:plain, :raw].freeze
        PROSE = /\p{L}{2,}\s+\p{L}{2,}/
        ACCENT = /[À-ÖØ-öø-ÿ]/
        LETTER = /\p{L}/
        MACHINE_TEXT = %r{\A[/#]|@|://|\A[a-z0-9]+([-_.][a-z0-9]+)+\z}

        def on_str(node)
          check(node) unless node.parent&.dstr_type?
        end

        def on_dstr(node)
          check(node) unless node.parent&.dstr_type?
        end

        private

        def check(node)
          return if skipped?(node)

          text = static_text(node)
          return unless text.match?(LETTER)
          return unless prose?(static_text(node, " value ")) || machine_free_text_position?(node, text)

          add_offense(node)
        end

        def machine_free_text_position?(node, text)
          text_position?(node) && !text.strip.match?(MACHINE_TEXT)
        end

        def skipped?(node)
          node.parent&.type?(:sym, :dsym, :regexp, :xstr) || ignored_context?(node)
        end

        def static_text(node, placeholder = "")
          return node.value.to_s if node.str_type?

          node.each_child_node.map { |child| child.str_type? ? child.value.to_s : placeholder }.join
        end

        def prose?(text)
          text = text.strip
          return true if text.match?(ACCENT)

          text.match?(/\A[[:upper:]]/) && text.match?(PROSE)
        end

        def ignored_context?(node)
          call = enclosing_call(node)
          return true if call && IGNORED_CALLS.include?(call.method_name)

          pair = node.each_ancestor(:pair).first
          pair&.key&.sym_type? && NON_TEXT_KEYS.include?(pair.key.value)
        end

        def enclosing_call(node)
          node.each_ancestor(:send, :csend, :block).first&.then do |ancestor|
            ancestor.block_type? ? ancestor.send_node : ancestor
          end
        end

        def text_position?(node)
          parent = node.parent
          return text_pair?(parent) if parent&.pair_type?
          return plain_call?(parent) if parent&.send_type?

          block_body?(node)
        end

        def text_pair?(pair)
          pair.key.sym_type? && TEXT_KEYS.include?(pair.key.value)
        end

        def plain_call?(send)
          send.receiver.nil? && PLAIN_CALLS.include?(send.method_name)
        end

        def block_body?(node)
          parent = node.parent
          return branch_in_block_body?(parent, node) if parent&.type?(:begin, :if)

          parent&.block_type? && parent.body.equal?(node) && phlex_block?(parent.send_node)
        end

        def branch_in_block_body?(parent, node)
          last_expression = parent.begin_type? ? parent.children.last.equal?(node) : !parent.condition.equal?(node)
          last_expression && block_body?(parent)
        end

        def phlex_block?(send)
          return false if BLOCK_METHODS_WITHOUT_TEXT.include?(send.method_name)

          send.receiver.nil? || send.method_name.start_with?(/[A-Z]/)
        end
      end
    end
  end
end
