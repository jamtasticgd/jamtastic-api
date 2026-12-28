# frozen_string_literal: true

module TranslationsHelper
  LOCALE_FILES = Rails.root.join("config/locales")

  def app_texts(locale)
    LOCALE_FILES.glob("*.#{locale}.yml").map { |file| texts_in(file) }.reduce({}, :merge)
  end

  def rails_texts(locale)
    texts_in(LOCALE_FILES.join("#{locale}.yml"))
  end

  def loaded_texts(locale)
    flatten_texts(I18n.backend.translations(do_init: true).fetch(locale))
  end

  def placeholders(text)
    text.to_s.scan(/%\{(\w+)\}/).flatten.uniq.sort
  end

  private

  def texts_in(file)
    flatten_texts(YAML.load_file(file, permitted_classes: [Symbol]).values.first)
  end

  def flatten_texts(tree, path = [])
    return { path.join(".") => tree } unless tree.is_a?(Hash)

    tree.reduce({}) { |flat, (key, value)| flat.merge(flatten_texts(value, [*path, key])) }
  end
end
