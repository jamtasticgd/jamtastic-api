# frozen_string_literal: true

# Changes an event's details.
#
# @!attribute [r] event
#   @return [Event] the event to change
# @!attribute [r] params
#   @return [Hash] any of `name`, `description`, `theme`, `starts_at`, `ends_at` and `itch_io_url`
#
# @example
#   result = Events::Update.call(event:, params: { theme: "Fogo e gelo" })
#   result.success? #=> true
#   result.event.theme #=> "Fogo e gelo"
module Events
  class Update
    include ApplicationInteractor

    attributes :event, :params

    def call
      fail!(record: event) unless event.update(params)

      success(event:)
    rescue ActiveRecord::RecordNotUnique
      event.errors.add(:itch_io_url, :taken)
      fail!(record: event)
    end
  end
end
