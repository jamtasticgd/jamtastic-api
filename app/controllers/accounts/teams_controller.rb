# frozen_string_literal: true

module Accounts
  class TeamsController < ApplicationController
    before_action :require_account

    def index
      authorize Team

      teams = policy_scope(Team).by_member(current_account)
        .includes(:event, :needed_skills, :team_members, owner_membership: :account).order(created_at: :desc)

      render json: { teams: TeamSerializer.render_as_hash(teams, view: :with_membership, account: current_account) }
    end
  end
end
