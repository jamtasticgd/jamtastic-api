# frozen_string_literal: true

module Admin
  module Teams
    class MembershipsController < ApplicationController
      def destroy
        team_member = policy_scope([:admin, TeamMember]).where(team_id: params.expect(:team_id))
          .find(params.expect(:id))
        authorize [:admin, team_member]

        TeamMembers::Remove.call(team_member:)

        head :no_content
      end
    end
  end
end
