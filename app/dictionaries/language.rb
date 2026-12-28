# frozen_string_literal: true

class Language < Dictionary
  self.data = I18n.available_locales.map { |locale| { id: locale.to_s } }
end
