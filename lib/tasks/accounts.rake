# frozen_string_literal: true

namespace :accounts do
  desc "Give an account admin access: bin/rails accounts:make_admin[email]"
  task :make_admin, [:email] => :environment do |_task, args|
    account = Account.find_by!(email: args.fetch(:email))
    account.update!(admin: true)
    puts "#{account.email} is now an admin"
  end
end
