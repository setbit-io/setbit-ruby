# frozen_string_literal: true

require "net/http"
require "json"
require "uri"
require "logger"

module SetBit
  # SetBit feature flag client
  #
  # @example
  #   client = SetBit::Client.new(
  #     api_key: "pk_abc123",
  #     tags: { env: "production", app: "web" }
  #   )
  #
  #   if client.enabled?("new-feature", user_id: "user_123")
  #     show_new_feature
  #   end
  class Client
    attr_reader :api_key, :tags, :base_url
    attr_accessor :logger

    # Initialize SetBit client
    #
    # @param api_key [String] SetBit API key (required)
    # @param tags [Hash] Tags for targeting (env, app, team, region, etc.)
    # @param base_url [String] API endpoint base URL
    # @param logger [Logger] Optional logger instance
    #
    # @raise [SetBit::Error] if API key is missing
    def initialize(api_key:, tags: {}, base_url: "https://flags.setbit.io", logger: nil)
      raise SetBit::Error, "API key is required" if api_key.nil? || api_key.empty?

      @api_key = api_key
      @tags = tags || {}
      @base_url = base_url.chomp("/")
      @logger = logger || Logger.new(nil) # Silent logger by default
    end

    # Check if a flag is enabled
    #
    # @param flag_name [String] Name of the flag to check
    # @param user_id [String] User identifier (required for analytics and billing)
    # @param default [Boolean] Default value if flag not found or API fails
    # @return [Boolean] true if flag is enabled, false otherwise
    def enabled?(flag_name, user_id:, default: false)
      url = URI("#{@base_url}/v1/evaluate")

      payload = {
        apiKey: @api_key,
        userId: user_id,
        tags: @tags,
        flagName: flag_name
      }

      http = Net::HTTP.new(url.host, url.port)
      http.use_ssl = url.scheme == "https"
      http.open_timeout = 5
      http.read_timeout = 5

      request = Net::HTTP::Post.new(url, "Content-Type" => "application/json")
      request.body = payload.to_json

      response = http.request(request)

      # Handle authentication errors
      if response.code == "401"
        @logger.error("Invalid API key")
        return default
      end

      # Handle other errors - fail open
      unless response.is_a?(Net::HTTPSuccess)
        @logger.error("API error #{response.code}, returning default: #{default}")
        return default
      end

      result = JSON.parse(response.body)
      result["enabled"] || default

    rescue JSON::ParserError => e
      @logger.error("Failed to parse API response: #{e.message}, returning default: #{default}")
      default
    rescue StandardError => e
      @logger.error("Failed to evaluate flag '#{flag_name}': #{e.message}, returning default: #{default}")
      default
    end

    # Get the variant for an A/B test experiment
    #
    # @param flag_name [String] Name of the experiment flag
    # @param user_id [String] User identifier (required)
    # @param default [String] Default variant if flag not found or API fails
    # @return [String] Variant name (e.g., "control", "variant_a", "variant_b")
    def variant(flag_name, user_id:, default: "control")
      url = URI("#{@base_url}/v1/evaluate")

      payload = {
        apiKey: @api_key,
        userId: user_id,
        tags: @tags,
        flagName: flag_name
      }

      http = Net::HTTP.new(url.host, url.port)
      http.use_ssl = url.scheme == "https"
      http.open_timeout = 5
      http.read_timeout = 5

      request = Net::HTTP::Post.new(url, "Content-Type" => "application/json")
      request.body = payload.to_json

      response = http.request(request)

      # Handle authentication errors
      if response.code == "401"
        @logger.error("Invalid API key")
        return default
      end

      # Handle other errors - fail open
      unless response.is_a?(Net::HTTPSuccess)
        @logger.error("API error #{response.code}, returning default: #{default}")
        return default
      end

      result = JSON.parse(response.body)

      # If flag is disabled, return default
      return default unless result["enabled"]

      result["variant"] || default

    rescue JSON::ParserError => e
      @logger.error("Failed to parse API response: #{e.message}, returning default: #{default}")
      default
    rescue StandardError => e
      @logger.error("Failed to get variant for '#{flag_name}': #{e.message}, returning default: #{default}")
      default
    end

    # Track a conversion event
    #
    # @param event_name [String] Name of the event (e.g., "purchase", "signup")
    # @param user_id [String] User identifier (required)
    # @param flag_name [String, nil] Optional flag name to associate with event
    # @param variant [String, nil] Optional variant the user was assigned to (for A/B test attribution)
    # @param metadata [Hash] Optional metadata hash
    # @return [void]
    #
    # @note Fails silently if tracking request fails (logs error but doesn't raise)
    #
    # @example Track conversion with variant attribution
    #   variant = client.variant("pricing-test", user_id: user_id)
    #   # ... later when user converts ...
    #   client.track("purchase", user_id: user_id, flag_name: "pricing-test", variant: variant)
    def track(event_name, user_id:, flag_name: nil, variant: nil, metadata: {})
      url = URI("#{@base_url}/v1/track")

      payload = {
        apiKey: @api_key,
        userId: user_id,
        eventName: event_name
      }

      payload[:flagName] = flag_name if flag_name
      payload[:variant] = variant if variant
      payload[:metadata] = metadata if metadata && !metadata.empty?

      http = Net::HTTP.new(url.host, url.port)
      http.use_ssl = url.scheme == "https"
      http.open_timeout = 5
      http.read_timeout = 5

      request = Net::HTTP::Post.new(url, "Content-Type" => "application/json")
      request.body = payload.to_json

      response = http.request(request)

      if response.is_a?(Net::HTTPSuccess)
        @logger.debug("Tracked event '#{event_name}' for user '#{user_id}'")
      else
        @logger.error("Failed to track event '#{event_name}': HTTP #{response.code}")
      end
    rescue StandardError => e
      @logger.error("Failed to track event '#{event_name}': #{e.message}")
    end
  end
end
