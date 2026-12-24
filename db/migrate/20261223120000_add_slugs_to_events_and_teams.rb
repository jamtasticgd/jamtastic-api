# frozen_string_literal: true

class AddSlugsToEventsAndTeams < ActiveRecord::Migration[8.1]
  def change
    change_table :events, bulk: true do |t|
      t.string :slug
      t.change_null :slug, false
      t.index :slug, unique: true
    end

    change_table :teams, bulk: true do |t|
      t.string :slug
      t.change_null :slug, false
      t.index [:event_id, :slug], unique: true
    end
  end
end
