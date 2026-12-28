# frozen_string_literal: true

class AccountsController < ApplicationController
  before_action :require_account

  def show
    authorize current_account

    render json: { account: AccountSerializer.render_as_hash(current_account, view: :private) }
  end

  def update
    authorize current_account

    result = Accounts::UpdateFlow.call(account: current_account, params: account_params.except(:skills),
                                       skills: account_params[:skills])

    if result.success?
      render json: { account: AccountSerializer.render_as_hash(result.account, view: :private) }
    else
      render_failure(result)
    end
  end

  private

  def account_params
    @account_params ||= params.expect(account: [:name, :telegram, :language, { skills: [] }])
  end
end
