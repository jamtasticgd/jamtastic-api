# frozen_string_literal: true

module Events
  class TeamsController < ApplicationController
    include EventTeamLookup

    before_action :require_account, only: [:create, :update, :destroy]

    def index
      authorize Team

      teams = policy_scope(Team).by_event(find_event).includes(:event, :needed_skills, :team_members,
                                                               owner_membership: :account)
        .order(closed: :asc, created_at: :desc)

      render json: { teams: TeamSerializer.render_as_hash(teams) }
    end

    def show
      team = policy_scope(Team).by_event(find_event)
        .includes(:event, :needed_skills, team_members: :account, owner_membership: :account)
        .find_by!(slug: params.expect(:slug))
      authorize team

      render_team(team)
    end

    def create
      authorize Team

      result = ::Teams::Create.call(account: current_account, event: find_event, params: team_params)

      if result.success?
        render_team(result.team, status: :created)
      else
        render_failure(result)
      end
    end

    def update
      team = find_team(params.expect(:slug))
      authorize team

      result = ::Teams::Update.call(team:, params: team_params)

      if result.success?
        render_team(result.team)
      else
        render_failure(result)
      end
    end

    def destroy
      team = find_team(params.expect(:slug))
      authorize team

      ::Teams::Destroy.call(team:)

      head :no_content
    end

    private

    def team_params
      params.expect(team: [:name, :description, :approve_new_members, :closed, { skills: [] }])
    end

    def render_team(team, status: :ok)
      render json: { team: TeamSerializer.render_as_hash(team, view: :detail, account: current_account) }, status:
    end
  end
end
