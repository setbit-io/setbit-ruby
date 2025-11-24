# frozen_string_literal: true

require "digest"

module SetBit
  module Utils
    # Compute a consistent percentage (0-99) for a given identifier
    # Uses SHA-256 hash to ensure consistent assignment
    #
    # @param identifier [String] User ID or other unique identifier
    # @return [Integer] Integer between 0 and 99 (inclusive)
    def self.compute_rollout_percentage(identifier)
      hash_bytes = Digest::SHA256.digest(identifier)
      # Use first 4 bytes to get a number
      hash_int = hash_bytes[0, 4].unpack1("N")
      hash_int % 100
    end

    # Select a variant using weighted random distribution
    #
    # @param variants [Hash] Hash mapping variant names to config with 'weight' key
    # @return [String] Selected variant name
    def self.select_variant(variants)
      return "control" if variants.nil? || variants.empty?

      total_weight = variants.values.sum { |v| v["weight"] || 0 }

      return variants.keys.first || "control" if total_weight.zero?

      rand_value = rand(total_weight)

      cumulative = 0
      variants.each do |name, config|
        cumulative += config["weight"] || 0
        return name if rand_value < cumulative
      end

      "control" # fallback
    end
  end
end
