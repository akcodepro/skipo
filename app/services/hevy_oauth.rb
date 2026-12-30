require "net/http"

# Talks to Hevy's token endpoint. Server to server only: the client secret
# never reaches the browser (Hevy Developer Terms, clause 3).
class HevyOauth
  TOKEN_URL = URI("https://hevy.com/api/token")

  class Error < StandardError; end

  def self.exchange_code(code)
    request_tokens(grant_type: "authorization_code", code: code)
  end

  # Shared with the refresh in #256.
  def self.request_tokens(params)
    http = Net::HTTP.new(TOKEN_URL.host, TOKEN_URL.port)
    http.use_ssl = true
    http.open_timeout = 5
    http.read_timeout = 10

    request = Net::HTTP::Post.new(TOKEN_URL)
    request.set_form_data(params.merge(
      client_id: ENV.fetch("HEVY_CLIENT_ID"),
      client_secret: ENV.fetch("HEVY_CLIENT_SECRET")
    ))

    response = http.request(request)
    # Only the status code goes in the error, never the body: keep tokens out of logs.
    raise Error, "Hevy token request failed (#{response.code})" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  rescue JSON::ParserError, Net::OpenTimeout, Net::ReadTimeout, SocketError => e
    raise Error, "Hevy token request failed (#{e.class})"
  end
end
