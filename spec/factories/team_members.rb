# frozen_string_literal: true

FactoryBot.define do
  factory :team_member do
    kind { :member }
    approved { true }

    trait :admin do
      kind { :admin }
    end

    trait :pending do
      approved { false }
    end
  end
end
