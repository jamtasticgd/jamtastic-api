# frozen_string_literal: true

module Teams
  class MembershipsController < Events::Teams::MembershipsController
    private

    def current_team
      policy_scope(Team).find(params.expect(:team_id))
    end
  end
end
