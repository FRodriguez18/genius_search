# frozen_string_literal: true

class Rack::Attack
  Rack::Attack.cache.store = Rails.cache

  # Throttle only the search endpoint
  throttle("search/results by ip", limit: 60, period: 60) do |req|
    next unless req.get?
    next unless req.path == "/search/results"
    req.ip
  end
end

Rack::Attack.throttled_responder = lambda do |env|
  match_data  = env["rack.attack.match_data"] || {}
  retry_after = match_data[:period].to_i

  body = { error: "Rate limit exceeded. Please try again later." }.to_json

  [
    429,
    {
      "Content-Type" => "application/json",
      "Retry-After" => retry_after.to_s
    },
    [body]
  ]
end
