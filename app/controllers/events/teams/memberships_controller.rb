# frozen_string_literal: true

module Events
  module Teams
    class MembershipsController < ApplicationController
      include EventTeamLookup

      before_action :require_account

      def create
        team = current_team
        authorize TeamMember.new(team:, account: current_account)

        result = TeamMembers::Join.call(team:, account: current_account)

        if result.success?
          render json: { membership: MembershipSerializer.render_as_hash(result.team_member) }, status: :created
        else
          render_failure(result)
        end
      end

      def destroy
        team_member = policy_scope(TeamMember).where(team: current_team).find(params.expect(:id))
        authorize team_member

        TeamMembers::Remove.call(team_member:)

        head :no_content
      end

      private

      def current_team
        find_team(params.expect(:team_slug))
      end
    end
  end
end
