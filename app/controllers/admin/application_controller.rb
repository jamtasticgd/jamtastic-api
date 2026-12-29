# frozen_string_literal: true

module Admin
  class ApplicationController < ::ApplicationController
    PER_PAGE = 50
    MAX_PAGE = 10_000

    before_action :require_account

    private

    def paginate(scope)
      page = text_param(:page).to_i.clamp(1, MAX_PAGE)
      meta = { page:, per_page: PER_PAGE, total: scope.unscope(:order).count }

      [scope.limit(PER_PAGE).offset((page - 1) * PER_PAGE), meta]
    end

    def search_text
      text_param(:q).presence
    end

    def text_param(key)
      value = params[key]
      value.is_a?(String) ? value.delete("\0") : nil
    end
  end
end
