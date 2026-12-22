# frozen_string_literal: true

module ItchIO
  class JamSerializer < Blueprinter::Base
    fields :url, :name, :starts_at, :ends_at
  end
end
