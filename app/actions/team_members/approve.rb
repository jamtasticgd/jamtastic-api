# frozen_string_literal: true

# Approves a membership that waits for the team owner's approval.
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

      team_member.update!(approved: true)
      success(team_member:)
    end
  end
end
