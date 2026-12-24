# frozen_string_literal: true

module Events
  module Teams
    module Memberships
      class ApprovalsController < ApplicationController
        include EventTeamLookup

        before_action :require_account

        def create
          team_member = policy_scope(TeamMember).where(team: current_team).find(params.expect(:membership_id))
          authorize team_member, :approve?

          result = TeamMembers::Approve.call(team_member:)

          if result.success?
            render json: { membership: MembershipSerializer.render_as_hash(result.team_member) }
          else
            render_failure(result)
          end
        end

        private

        def current_team
          find_team(params.expect(:team_slug))
        end
      end
    end
  end
end
