# frozen_string_literal: true

class MoveUsersToRodauthAccounts < ActiveRecord::Migration[8.1]
  DEVISE_COLUMNS = {
    reset_password_token: :string,
    reset_password_sent_at: :datetime,
    remember_created_at: :datetime,
    sign_in_count: :integer,
    current_sign_in_at: :datetime,
    last_sign_in_at: :datetime,
    current_sign_in_ip: :inet,
    last_sign_in_ip: :inet,
    confirmation_token: :string,
    confirmed_at: :datetime,
    confirmation_sent_at: :datetime,
    unconfirmed_email: :string,
    tokens: :json,
    provider: :string,
    uid: :string
  }.freeze

  def up
    enable_extension "citext"

    rename_table :users, :accounts
    rename_column :team_members, :user_id, :account_id
    rename_column :known_skills, :user_id, :account_id

    change_column :accounts, :email, :citext, null: false, default: nil
    change_table :accounts, bulk: true do |t|
      t.integer :status, null: false, default: 1
      t.boolean :admin, null: false, default: false
    end
    rename_column :accounts, :encrypted_password, :password_hash
    change_table :accounts, bulk: true do |t|
      t.change_null :password_hash, true
      t.change_default :password_hash, from: "", to: nil
      t.change_default :created_at, from: nil, to: -> { "CURRENT_TIMESTAMP" }
      t.change_default :updated_at, from: nil, to: -> { "CURRENT_TIMESTAMP" }
    end

    execute "UPDATE accounts SET status = 2 WHERE confirmed_at IS NOT NULL"
    execute "UPDATE accounts SET password_hash = NULL WHERE password_hash = ''"

    DEVISE_COLUMNS.each_key { |column| remove_column :accounts, column }

    create_rodauth_tables
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def create_rodauth_tables
    create_table :account_verification_keys, id: :uuid, default: nil do |t|
      t.foreign_key :accounts, column: :id
      t.string :key, null: false
      t.datetime :requested_at, null: false, default: -> { "CURRENT_TIMESTAMP" }
      t.datetime :email_last_sent, null: false, default: -> { "CURRENT_TIMESTAMP" }
    end

    create_table :account_password_reset_keys, id: :uuid, default: nil do |t|
      t.foreign_key :accounts, column: :id
      t.string :key, null: false
      t.datetime :deadline, null: false
      t.datetime :email_last_sent, null: false, default: -> { "CURRENT_TIMESTAMP" }
    end

    create_table :account_jwt_refresh_keys do |t|
      t.references :account, type: :uuid, null: false, foreign_key: true
      t.string :key, null: false
      t.datetime :deadline, null: false
    end
  end
end
