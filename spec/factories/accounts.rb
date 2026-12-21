# frozen_string_literal: true

FactoryBot.define do
  factory :account do
    sequence(:email) { |n| "account#{n}@example.com" }
    sequence(:name) { |n| "Pessoa #{n}" }
    password_hash { BCrypt::Password.create("password", cost: BCrypt::Engine::MIN_COST) }
    status { :verified }

    trait :unverified do
      status { :unverified }
    end

    trait :admin do
      admin { true }
    end
  end
end
