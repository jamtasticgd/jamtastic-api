# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Locale files" do
  include TranslationsHelper

  I18n.available_locales.each do |locale|
    describe locale.to_s do
      it "has every text the other languages have" do
        every_key = I18n.available_locales.flat_map { |other| app_texts(other).keys }.uniq

        expect(every_key - app_texts(locale).keys).to be_empty
      end

      it "has every validation message" do
        messages = rails_texts(I18n.default_locale).keys.grep(/\A(activerecord\.)?errors\.messages\./)

        expect(messages - loaded_texts(locale).keys).to be_empty
      end

      it "fills in the same values as the default language" do
        texts = app_texts(locale)
        different = app_texts(I18n.default_locale).reject { |key, text| placeholders(texts[key]) == placeholders(text) }

        expect(different).to be_empty
      end
    end
  end

  describe "the Rails defaults in Spanish" do
    it "have every text the Portuguese ones have" do
      expect(rails_texts(:"pt-BR").keys - rails_texts(:es).keys).to be_empty
    end
  end
end
