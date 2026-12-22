# frozen_string_literal: true

class AddItchIOUrlToEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :events, :itch_io_url, :string
    add_index :events, :itch_io_url, unique: true
  end
end
