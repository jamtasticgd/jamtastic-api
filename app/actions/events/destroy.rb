# frozen_string_literal: true

# Deletes an event that has no teams. Fails when it has teams, including one created while it was being deleted.
#
# @!attribute [r] event
#   @return [Event] the event to delete
#
# @example
#   result = Events::Destroy.call(event:)
#   result.success? #=> true
#   result.event.destroyed? #=> true
module Events
  class Destroy
    include ApplicationInteractor

    attributes :event

    def call
      fail!(record: event) unless event.destroy

      success(event:)
    rescue ActiveRecord::InvalidForeignKey
      fail!(error: t(".has_teams"))
    end
  end
end
