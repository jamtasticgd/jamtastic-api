# frozen_string_literal: true

# Changes a team's details. Replaces the skills it looks for when `skills` is given.
#
# @!attribute [r] team
#   @return [Team] the team to change
# @!attribute [r] params
#   @return [Hash] any of `name`, `description`, `approve_new_members`, `closed` and `skills`
#
# @example
#   result = Teams::Update.call(team:, params: { name: "Pixel Pirates", closed: true, skills: ["audio"] })
#   result.success? #=> true
#   result.team.skills #=> ["audio"]
module Teams
  class Update
    include ApplicationInteractor

    attributes :team, :params

    def call
      team.assign_attributes(params.except(:skills))
      replace_skills(params[:skills]) if params.key?(:skills)

      fail!(record: team) unless team.save

      team.needed_skills.reset
      success(team:)
    end

    private

    def replace_skills(skills)
      team.needed_skills.each(&:mark_for_destruction)
      Array(skills).uniq.each { |skill| team.needed_skills.build(skill:) }
    end
  end
end
