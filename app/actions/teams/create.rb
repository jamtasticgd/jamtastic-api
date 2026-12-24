# frozen_string_literal: true

# Creates a team in an event, owned by the account, with the skills it looks for. Fails when the event has ended.
#
# @!attribute [r] account
#   @return [Account] the team's owner
# @!attribute [r] event
#   @return [Event, nil] the event (game jam) the team is made for
# @!attribute [r] params
#   @return [Hash] `name`, `description`, `approve_new_members`, `skills` (codes from {Skill}) and, optionally,
#     `closed`
#
# @example
#   result = Teams::Create.call(account: current_account, event:, params: { name: "Pixel Pirates", description: "...",
#                                                                  approve_new_members: true, skills: ["code"] })
#   result.success? #=> true
#   result.team.owner #=> current_account
module Teams
  class Create
    include ApplicationInteractor

    attributes :account, :event, :params

    def call
      fail!(error: t(".event_ended")) if event&.ended?

      team = Team.new(params.except(:skills, :event_id).merge(event:))
      Array(params[:skills]).uniq.each { |skill| team.needed_skills.build(skill:) }
      team.team_members.build(account:, kind: :admin, approved: true)

      fail!(record: team) unless team.save_with_unique_slug

      success(team:)
    end
  end
end
