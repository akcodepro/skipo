RubyLLM.configure do |config|
  config.mistral_api_key = ENV["MISTRAL_API_KEY"]

  # Generations take 2 to 4 s (production logs, Dec 2026). RubyLLM's defaults
  # (300 s, 3 retries) could hold the single job worker for ~40 min.
  # Worst case now: 30 s × 2 tries × 2 job attempts = 2 min, under the 10 min status expiry.
  config.request_timeout = 30
  config.max_retries = 1
end
