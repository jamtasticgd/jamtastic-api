# frozen_string_literal: true

FactoryBot.define do
  factory :event do
    sequence(:name) { |n| "Jam #{n}" }
    starts_at { 1.day.ago }
    ends_at { 2.days.from_now }

    trait :upcoming do
      starts_at { 1.week.from_now }
      ends_at { 10.days.from_now }
    end

    trait :past do
      starts_at { 10.days.ago }
      ends_at { 7.days.ago }
    end
  end
end
