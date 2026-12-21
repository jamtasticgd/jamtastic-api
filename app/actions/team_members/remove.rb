# frozen_string_literal: true

# Removes a membership: a member leaving (or cancelling a pending request) or the owner removing someone.
#
# @!attribute [r] team_member
#   @return [TeamMember] the membership to remove
#
# @example
#   result = TeamMembers::Remove.call(team_member:)
#   result.success? #=> true
#   result.team_member.destroyed? #=> true
module TeamMembers
  class Remove
    include ApplicationInteractor

    attributes :team_member

    def call
      team_member.destroy!

      success(team_member:)
    end
  end
end
