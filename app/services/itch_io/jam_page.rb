# frozen_string_literal: true

module ItchIo
  class JamPage
    HOSTS = ["itch.io", "www.itch.io"].freeze
    JAM_PATH = %r{\A/jam/([a-z0-9_-]+)(?:/|\z)}i
    JAM_DATA = /new I\.ViewJam\([^,]+,\s*(\{.*?\})\);/
    USER_AGENT = "Jamtastic (+https://jamtastic.org)"
    TIMEOUT = 5
    DEADLINE = 10
    MAX_BYTES = 2.megabytes
    NETWORK_ERRORS = [
      Net::OpenTimeout, Net::ReadTimeout, SocketError, IOError, SystemCallError, OpenSSL::SSL::SSLError,
      Net::HTTPBadResponse, Zlib::Error
    ].freeze

    class Abandoned < StandardError; end

    def self.canonical_url(url)
      uri = URI.parse(url.to_s.strip)
      return unless uri.is_a?(URI::HTTP) && HOSTS.include?(uri.host&.downcase)

      slug = uri.path.to_s[JAM_PATH, 1]
      "https://itch.io/jam/#{slug.downcase}" if slug
    rescue URI::InvalidURIError
      nil
    end

    attr_reader :url

    def initialize(url)
      @url = url
    end

    def call
      body = fetch
      data = body && jam_data(body)

      ItchJam.new(url:, name: body && title(body), starts_at: time(data, "start_date"), ends_at: time(data, "end_date"))
    end

    private

    def fetch
      uri = URI(url)
      Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: TIMEOUT, read_timeout: TIMEOUT,
                                          write_timeout: TIMEOUT) do |http|
        http.request(Net::HTTP::Get.new(uri, "User-Agent" => USER_AGENT, "Accept" => "text/html")) do |response|
          break unless response.is_a?(Net::HTTPOK)

          break read(response)
        end
      end
    rescue *NETWORK_ERRORS, Abandoned => e
      Rails.logger.warn("itch.io jam page #{url} failed: #{e.class}")
      nil
    end

    def read(response)
      body = +""
      deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + DEADLINE
      response.read_body do |chunk|
        body << chunk
        raise Abandoned if body.bytesize > MAX_BYTES || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
      end
      body.force_encoding(Encoding::UTF_8).scrub
    end

    def title(body)
      Nokogiri::HTML5(body).at_css('meta[property="og:title"]')&.[]("content")&.strip.presence
    end

    def jam_data(body)
      JSON.parse(body[JAM_DATA, 1].to_s)
    rescue JSON::ParserError
      nil
    end

    def time(data, key)
      value = data.is_a?(Hash) ? data[key] : nil
      ActiveSupport::TimeZone["UTC"].strptime(value, "%Y-%m-%d %H:%M:%S") if value.is_a?(String)
    rescue ArgumentError
      nil
    end
  end
end
