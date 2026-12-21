# frozen_string_literal: true

FactoryBot.define do
  factory :group do
    name { "telegram" }
    member_count { 300 }
  end
end
