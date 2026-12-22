# frozen_string_literal: true

module ItchIO
  class JamsController < ApplicationController
    before_action :require_account

    def show
      authorize Event, :create?

      result = ItchIO::FetchJam.call(url: params.expect(:url))

      if result.success?
        render json: { jam: ItchIO::JamSerializer.render_as_hash(result.jam) }
      else
        render_failure(result)
      end
    end
  end
end
