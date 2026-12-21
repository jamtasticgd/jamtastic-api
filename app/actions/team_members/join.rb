# frozen_string_literal: true

# Adds an account to a team as a member. The membership waits for the owner's approval when the team
# approves new members, and is approved right away otherwise. A closed team, or one whose jam has ended,
# takes no one.
#
# @!attribute [r] team
#   @return [Team] the team to join
# @!attribute [r] account
#   @return [Account] the account joining
#
# @example
#   result = TeamMembers::Join.call(team:, account: current_account)
#   result.success? #=> true
#   result.team_member.approved? #=> false
module TeamMembers
  class Join
    include ApplicationInteractor

    attributes :team, :account

    def call
      fail!(error: t(".event_ended")) if team.event.ended?
      fail!(error: t(".team_closed")) if team.closed?
      fail!(error: t(".already_a_member")) if team.team_members.by_account(account).exists?

      team_member = team.team_members.create!(account:, kind: :member, approved: !team.approve_new_members)
      success(team_member:)
    rescue ActiveRecord::RecordNotUnique
      fail!(error: t(".already_a_member"))
    end
  end
end
