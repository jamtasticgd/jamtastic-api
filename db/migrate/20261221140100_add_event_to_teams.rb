# frozen_string_literal: true

class AddEventToTeams < ActiveRecord::Migration[8.1]
  def change
    add_reference :teams, :event, type: :uuid, foreign_key: true, index: true
    change_column_null :teams, :event_id, false
  end
end
