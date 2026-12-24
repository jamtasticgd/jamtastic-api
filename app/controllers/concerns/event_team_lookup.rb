# frozen_string_literal: true

module EventTeamLookup
  private

  def find_event
    policy_scope(Event).by_slug_or_id(params.expect(:event_slug)).take!
  end

  def find_team(slug)
    policy_scope(Team).by_event(find_event).find_by!(slug:)
  end
end
