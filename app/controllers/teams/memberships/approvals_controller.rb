# frozen_string_literal: true

module Teams
  module Memberships
    class ApprovalsController < Events::Teams::Memberships::ApprovalsController
      private

      def current_team
        policy_scope(Team).find(params.expect(:team_id))
      end
    end
  end
end
