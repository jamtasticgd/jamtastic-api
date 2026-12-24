# frozen_string_literal: true

class EventSerializer < Blueprinter::Base
  identifier :id

  fields :slug, :name, :description, :theme, :starts_at, :ends_at, :itch_io_url, :teams_count

  view :reference do
    excludes :description, :theme, :itch_io_url, :teams_count
  end
end
