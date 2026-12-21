# frozen_string_literal: true

class TeamsController < ApplicationController
  before_action :require_account, only: [:create, :update, :destroy]

  def index
    authorize Team

    teams = policy_scope(Team).includes(:event, :needed_skills, :team_members,
                                        owner_membership: :account).order(closed: :asc, created_at: :desc)

    render json: { teams: TeamSerializer.render_as_hash(teams) }
  end

  def show
    team = policy_scope(Team).includes(:event, :needed_skills, team_members: :account, owner_membership: :account)
      .find(params.expect(:id))
    authorize team

    render_team(team)
  end

  def create
    authorize Team

    event = policy_scope(Event).find_by(id: team_params[:event_id])
    result = Teams::Create.call(account: current_account, event:, params: team_params)

    if result.success?
      render_team(result.team, status: :created)
    else
      render_failure(result)
    end
  end

  def update
    team = policy_scope(Team).find(params.expect(:id))
    authorize team

    result = Teams::Update.call(team:, params: team_params.except(:event_id))

    if result.success?
      render_team(result.team)
    else
      render_failure(result)
    end
  end

  def destroy
    team = policy_scope(Team).find(params.expect(:id))
    authorize team

    Teams::Destroy.call(team:)

    head :no_content
  end

  private

  def team_params
    params.expect(team: [:event_id, :name, :description, :approve_new_members, :closed, { skills: [] }])
  end

  def render_team(team, status: :ok)
    render json: { team: TeamSerializer.render_as_hash(team, view: :detail, account: current_account) }, status:
  end
end
