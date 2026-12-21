# frozen_string_literal: true

require "rubocop"

Dir[File.join(__dir__, "jamtastic", "*.rb")].each { |file| require file }
