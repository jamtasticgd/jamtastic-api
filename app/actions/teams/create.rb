# frozen_string_literal: true

# Creates a team owned by the account, with the skills it looks for.
#
# @!attribute [r] account
#   @return [Account] the team's owner
# @!attribute [r] params
#   @return [Hash] `name`, `description`, `approve_new_members`, `skills` (codes from {Skill}) and, optionally,
#     `closed`
#
# @example
#   result = Teams::Create.call(account: current_account, params: { name: "Pixel Pirates", description: "...",
#                                                                  approve_new_members: true, skills: ["code"] })
#   result.success? #=> true
#   result.team.owner #=> current_account
module Teams
  class Create
    include ApplicationInteractor

    attributes :account, :params

    def call
      team = Team.new(params.except(:skills))
      Array(params[:skills]).uniq.each { |skill| team.needed_skills.build(skill:) }
      team.team_members.build(account:, kind: :admin, approved: true)

      fail!(record: team) unless team.save

      success(team:)
    end
  end
end
