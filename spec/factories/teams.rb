# frozen_string_literal: true

FactoryBot.define do
  factory :team do
    sequence(:name) { |n| "Time #{n}" }
    description { "Um time para a próxima jam." }
    approve_new_members { false }

    transient do
      owner { nil }
    end

    trait :approving_members do
      approve_new_members { true }
    end

    trait :closed do
      closed { true }
    end

    trait :with_event do
      event { association :event }
    end

    trait :with_owner do
      after(:create) do |team, evaluator|
        create(:team_member, :admin, team:, account: evaluator.owner || create(:account))
      end
    end
  end
end
