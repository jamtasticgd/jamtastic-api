# frozen_string_literal: true

class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events, id: :uuid do |t|
      t.string :name, null: false
      t.text :description
      t.string :theme
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.integer :teams_count, null: false, default: 0

      t.timestamps
      t.index :starts_at
    end
  end
end
