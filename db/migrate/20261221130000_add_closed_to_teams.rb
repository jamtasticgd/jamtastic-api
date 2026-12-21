# frozen_string_literal: true

class AddClosedToTeams < ActiveRecord::Migration[8.1]
  def change
    add_column :teams, :closed, :boolean, default: false, null: false
  end
end
