# frozen_string_literal: true

class EventsController < ApplicationController
  before_action :require_account, only: [:create, :update, :destroy]

  def index
    authorize Event

    events = policy_scope(Event).by_relevance

    render json: { events: EventSerializer.render_as_hash(events) }
  end

  def show
    event = policy_scope(Event).by_slug_or_id(params.expect(:slug)).take!
    authorize event

    render_event(event)
  end

  def create
    authorize Event

    result = Events::Create.call(params: event_params)

    if result.success?
      render_event(result.event, status: :created)
    else
      render_failure(result)
    end
  end

  def update
    event = policy_scope(Event).by_slug_or_id(params.expect(:slug)).take!
    authorize event

    result = Events::Update.call(event:, params: event_params)

    if result.success?
      render_event(result.event)
    else
      render_failure(result)
    end
  end

  def destroy
    event = policy_scope(Event).by_slug_or_id(params.expect(:slug)).take!
    authorize event

    result = Events::Destroy.call(event:)

    if result.success?
      head :no_content
    else
      render_failure(result)
    end
  end

  private

  def event_params
    params.expect(event: [:name, :description, :theme, :starts_at, :ends_at, :itch_io_url])
  end

  def render_event(event, status: :ok)
    render json: { event: EventSerializer.render_as_hash(event) }, status:
  end
end
