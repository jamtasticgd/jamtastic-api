# frozen_string_literal: true

class AddEventToTeams < ActiveRecord::Migration[8.1]
  def up
    add_reference :teams, :event, type: :uuid, foreign_key: true, index: true

    execute <<~SQL.squish
      INSERT INTO events (name, starts_at, ends_at, created_at, updated_at)
      SELECT 'Jamtastic', MIN(created_at), NOW(), NOW(), NOW() FROM teams HAVING COUNT(*) > 0
    SQL
    execute "UPDATE teams SET event_id = (SELECT id FROM events WHERE name = 'Jamtastic' LIMIT 1)"
    execute "UPDATE events SET teams_count = (SELECT COUNT(*) FROM teams WHERE teams.event_id = events.id)"

    change_column_null :teams, :event_id, false
  end

  def down
    remove_reference :teams, :event, foreign_key: true, index: true
  end
end
