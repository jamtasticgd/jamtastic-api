# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pundit::Authorization
  include Translatable

  after_action :verify_authorized

  before_action :set_current_account

  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: t(".not_found") }, status: :not_found
  end

  rescue_from Pundit::NotAuthorizedError do
    render json: { error: t(".forbidden") }, status: :forbidden
  end

  rescue_from ActionController::ParameterMissing do |exception|
    render json: { errors: [{ field: exception.param.to_s, message: t(".missing") }] }, status: :unprocessable_content
  end

  private

  def current_account
    Current.account
  end

  def pundit_user
    current_account
  end

  def require_account
    rodauth.require_account
  end

  def set_current_account
    Current.account = rodauth.rails_account if rodauth.logged_in?
    Sentry.set_user(id: Current.account&.id)
  end

  def render_failure(result)
    if result.record
      render json: ErrorsSerializer.render_as_hash(result.record), status: :unprocessable_content
    else
      render json: { errors: [{ field: nil, message: result.error }] }, status: :unprocessable_content
    end
  end
end
