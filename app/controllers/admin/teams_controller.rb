# frozen_string_literal: true

module Admin
  class TeamsController < ApplicationController
    def index
      authorize [:admin, Team]

      teams = policy_scope([:admin, Team])
      teams = teams.matching(search_text) if search_text
      teams, meta = paginate(teams.includes(:event, :needed_skills, :team_members, owner_membership: :account)
        .order(created_at: :desc, id: :desc))

      render json: { teams: TeamSerializer.render_as_hash(teams, view: :admin), meta: }
    end

    def show
      team = policy_scope([:admin, Team])
        .includes(:event, :needed_skills, team_members: :account, owner_membership: :account)
        .find(params.expect(:id))
      authorize [:admin, team]

      render json: { team: TeamSerializer.render_as_hash(team, view: :admin_detail) }
    end

    def destroy
      team = policy_scope([:admin, Team]).find(params.expect(:id))
      authorize [:admin, team]

      ::Teams::Destroy.call(team:)

      head :no_content
    end
  end
end
