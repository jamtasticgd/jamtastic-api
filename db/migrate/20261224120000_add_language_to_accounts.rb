# frozen_string_literal: true

class AddLanguageToAccounts < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts, :language, :string, null: false, default: "pt-BR"
  end
end
