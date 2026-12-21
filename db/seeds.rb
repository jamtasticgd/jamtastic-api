# frozen_string_literal: true

Group.create_with(member_count: 326).find_or_create_by!(name: "telegram")

Company.create_with(
  email: "hello@sometripleastudio.com", facebook: "sometripleastudio", twitter: "someaaastudio",
  url: "https://sometripleastudio.com/"
).find_or_create_by!(name: "An awesome AAA studios")

Company.create_with(
  email: "hello@indiegamestudio.com", facebook: "indiegamestudio", twitter: "indiegamestudio",
  url: "http://indiegamestudio.com"
).find_or_create_by!(name: "An indie game studio")

load Rails.root.join("db/seeds/development.rb") if Rails.env.development?
