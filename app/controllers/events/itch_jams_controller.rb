# frozen_string_literal: true

module Events
  class ItchJamsController < ApplicationController
    before_action :require_account

    def show
      authorize Event, :create?

      result = Events::FetchItchJam.call(url: params.expect(:url))

      if result.success?
        render json: { itch_jam: ItchJamSerializer.render_as_hash(result.itch_jam) }
      else
        render_failure(result)
      end
    end
  end
end
