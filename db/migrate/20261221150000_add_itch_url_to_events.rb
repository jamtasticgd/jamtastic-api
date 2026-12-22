# frozen_string_literal: true

class AddItchUrlToEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :events, :itch_url, :string
    add_index :events, :itch_url, unique: true
  end
end
