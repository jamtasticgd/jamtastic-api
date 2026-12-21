# frozen_string_literal: true

module Events
  class TeamsController < ApplicationController
    before_action :require_account, only: [:create]

    def index
      authorize Team

      event = policy_scope(Event).find(params.expect(:event_id))
      teams = policy_scope(Team).by_event(event).includes(:event, :needed_skills, :team_members,
                                                          owner_membership: :account)
        .order(closed: :asc, created_at: :desc)

      render json: { teams: TeamSerializer.render_as_hash(teams) }
    end

    def create
      authorize Team

      event = policy_scope(Event).find(params.expect(:event_id))
      result = Teams::Create.call(account: current_account, event:, params: team_params)

      if result.success?
        render json: { team: TeamSerializer.render_as_hash(result.team, view: :detail, account: current_account) },
               status: :created
      else
        render_failure(result)
      end
    end

    private

    def team_params
      params.expect(team: [:name, :description, :approve_new_members, :closed, { skills: [] }])
    end
  end
end
