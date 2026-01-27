require "faraday"

module Genius
  class Client
    BASE_URL = "https://api.genius.com"

    def initialize(token: Rails.application.credentials.dig(:genius, :access_token))
      @token = token
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request :url_encoded
        f.response :json
        f.adapter Faraday.default_adapter
        f.options.timeout = 5
        f.options.open_timeout = 2
      end
    end

    def get(path, params = {})
      resp = @conn.get(path, params) do |req|
        req.headers["Authorization"] = "Bearer #{@token}"
      end

      raise Errors::UpstreamError, "HTTP #{resp.status}" unless resp.success?
      resp.body
    rescue Faraday::TimeoutError, Faraday::ConnectionFailed
      raise Errors::UpstreamTimeout
    end
  end
end
