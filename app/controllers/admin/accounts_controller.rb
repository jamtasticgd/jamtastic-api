# frozen_string_literal: true

module Admin
  class AccountsController < ApplicationController
    def index
      authorize [:admin, Account]

      accounts = policy_scope([:admin, Account])
      accounts = accounts.matching(search_text) if search_text
      accounts, meta = paginate(accounts.includes(:known_skills).order(created_at: :desc, id: :desc))

      render json: { accounts: AccountSerializer.render_as_hash(accounts, view: :admin), meta: }
    end

    def show
      account = policy_scope([:admin, Account]).includes(:known_skills, team_members: { team: :event })
        .find(params.expect(:id))
      authorize [:admin, account]

      render json: { account: AccountSerializer.render_as_hash(account, view: :admin_detail) }
    end

    def destroy
      account = policy_scope([:admin, Account]).find(params.expect(:id))
      authorize [:admin, account]

      Accounts::Destroy.call(account:)

      head :no_content
    end
  end
end
