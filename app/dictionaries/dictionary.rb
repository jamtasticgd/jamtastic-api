# frozen_string_literal: true

class Dictionary < ActiveHash::Base
  class << self
    delegate :each, :map, to: :all

    def find_by(conditions)
      return find_by_id(conditions[:id]) if conditions in { id: String | Symbol | Integer | nil, **nil }

      super
    end
  end

  include ActiveHash::Enum
  include Singleton
end
