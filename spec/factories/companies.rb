# frozen_string_literal: true

FactoryBot.define do
  factory :company do
    sequence(:name) { |n| "Studio #{n}" }
  end
end
