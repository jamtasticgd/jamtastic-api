# frozen_string_literal: true

# Deletes a team with its memberships and skills.
#
# @!attribute [r] team
#   @return [Team] the team to delete
#
# @example
#   result = Teams::Destroy.call(team:)
#   result.success? #=> true
#   result.team.destroyed? #=> true
module Teams
  class Destroy
    include ApplicationInteractor

    attributes :team

    def call
      team.destroy!

      success(team:)
    end
  end
end
