# frozen_string_literal: true

# Approves a membership that waits for the team owner's approval. Fails once the team's jam has ended.
#
# @!attribute [r] team_member
#   @return [TeamMember] the pending membership
#
# @example
#   result = TeamMembers::Approve.call(team_member:)
#   result.success? #=> true
#   result.team_member.approved? #=> true
module TeamMembers
  class Approve
    include ApplicationInteractor

    attributes :team_member

    def call
      fail!(error: t(".already_approved")) if team_member.approved?
      fail!(error: t(".event_ended")) if team_member.team.event.ended?

      team_member.update!(approved: true)
      success(team_member:)
    end
  end
end
