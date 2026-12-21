# frozen_string_literal: true

module Teams
  class MembershipsController < ApplicationController
    before_action :require_account

    def create
      team = policy_scope(Team).find(params.expect(:team_id))
      authorize TeamMember.new(team:, account: current_account)

      result = TeamMembers::Join.call(team:, account: current_account)

      if result.success?
        render json: { membership: MembershipSerializer.render_as_hash(result.team_member) }, status: :created
      else
        render_failure(result)
      end
    end

    def destroy
      team_member = policy_scope(TeamMember).where(team_id: params.expect(:team_id)).find(params.expect(:id))
      authorize team_member

      TeamMembers::Remove.call(team_member:)

      head :no_content
    end
  end
end
