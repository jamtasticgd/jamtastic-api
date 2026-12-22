# frozen_string_literal: true

# Creates an event (a game jam) that teams are made for.
#
# @!attribute [r] params
#   @return [Hash] `name`, `starts_at` and `ends_at` (required), `description`, `theme` and `itch_io_url`
#
# @example
#   result = Events::Create.call(params: { name: "Jam de Verão", starts_at: 1.week.from_now, ends_at: 9.days.from_now })
#   result.success? #=> true
#   result.event.persisted? #=> true
module Events
  class Create
    include ApplicationInteractor

    attributes :params

    def call
      event = Event.new(params)
      fail!(record: event) unless event.save

      success(event:)
    rescue ActiveRecord::RecordNotUnique
      event.errors.add(:itch_io_url, :taken)
      fail!(record: event)
    end
  end
end
