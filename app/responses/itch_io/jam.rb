# frozen_string_literal: true

module ItchIO
  # A game jam read from its itch.io page. Every field but `url` is nil when the page couldn't be read.
  Jam = Data.define(:url, :name, :starts_at, :ends_at) do
    def found?
      [name, starts_at, ends_at].all?(&:present?)
    end
  end
end
