require "net/http"
require "json"
require "uri"
require "openssl"

module Satellite
  class ApiClient
    class Error < StandardError; end

    def initialize(source_system)
      @source = source_system
      raise ArgumentError, "source system base_url is required" if @source.base_url.blank?
    end

    def get(path, params = {})
      uri = build_uri(path, params)
      request = Net::HTTP::Get.new(uri)
      request["Accept"] = "application/json"
      request["Content-Type"] = "application/json"
      apply_authentication(request)

      response = http_for(uri).request(request)
      return JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)

      raise Error, "GET #{uri.path} failed: HTTP #{response.code} #{response.body.to_s[0, 500]}"
    rescue JSON::ParserError => e
      raise Error, "Invalid JSON from #{uri}: #{e.message}"
    end

    def paged_get(path, params = {}, per_page: 250)
      page = 1
      loop do
        payload = get(path, params.merge(page: page, per_page: per_page))
        results = payload.is_a?(Hash) ? (payload["results"] || payload["items"] || []) : Array(payload)
        yield results, payload
        break if results.empty?

        total = payload.is_a?(Hash) ? payload["total"].to_i : results.length
        subtotal = payload.is_a?(Hash) ? payload["subtotal"].to_i : total
        expected_total = [subtotal, total].reject(&:zero?).min
        break if results.length < per_page
        break if expected_total && page * per_page >= expected_total

        page += 1
      end
    end

    private

    def build_uri(path, params)
      base = @source.base_url.end_with?("/") ? @source.base_url : "#{@source.base_url}/"
      uri = URI.join(base, path.sub(%r{^/}, ""))
      query = URI.decode_www_form(uri.query.to_s)
      params.each { |key, value| query << [key.to_s, value.to_s] unless value.nil? }
      uri.query = URI.encode_www_form(query) unless query.empty?
      uri
    end

    def apply_authentication(request)
      prefix = @source.credentials_prefix
      token = ENV["#{prefix}_SATELLITE_TOKEN"]
      username = ENV["#{prefix}_SATELLITE_USERNAME"]
      password = ENV["#{prefix}_SATELLITE_PASSWORD"]

      if token.present?
        request["Authorization"] = "Bearer #{token}"
      elsif username.present? && password.present?
        request.basic_auth(username, password)
      else
        raise Error, "No API credentials configured for #{@source.name}; expected #{prefix}_SATELLITE_TOKEN or username/password variables"
      end
    end

    def http_for(uri)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = @source.api_timeout_seconds || 60
      http.read_timeout = @source.api_timeout_seconds || 60
      if http.use_ssl?
        http.verify_mode = @source.verify_ssl? ? OpenSSL::SSL::VERIFY_PEER : OpenSSL::SSL::VERIFY_NONE
        ca_file = ENV["SATELLITE_CA_FILE"]
        http.ca_file = ca_file if ca_file.present?
      end
      http
    end
  end
end
