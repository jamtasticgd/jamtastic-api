# frozen_string_literal: true

class EventSerializer < Blueprinter::Base
  identifier :id

  fields :name, :description, :theme, :starts_at, :ends_at, :teams_count

  view :reference do
    excludes :description, :theme, :starts_at, :ends_at, :teams_count
  end
end
