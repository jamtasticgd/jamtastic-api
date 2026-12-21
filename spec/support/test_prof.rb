# frozen_string_literal: true

require "test_prof/recipes/rspec/before_all"
require "test_prof/recipes/rspec/let_it_be"

module LetItBeRefind
  def self.call(record)
    return record.class.unscoped.find(record.id) if record.is_a?(ActiveRecord::Base)
    return record unless record.respond_to?(:to_ary)

    by_key = refind_all(record.grep(ActiveRecord::Base)).index_by { |rec| [rec.class, rec.id] }
    record.map { |rec| rec.is_a?(ActiveRecord::Base) ? by_key.fetch([rec.class, rec.id]) : rec }
  end

  def self.refind_all(records)
    records.group_by(&:class).flat_map { |klass, group| klass.unscoped.where(id: group.map(&:id)).to_a }
  end
end

TestProf::LetItBe.modifiers.delete(:refind)

TestProf::LetItBe.configure do |config|
  config.register_modifier :refind do |record, val|
    next record unless val

    Prosopite.pause { LetItBeRefind.call(record) }
  end
end
