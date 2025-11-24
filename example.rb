#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative "lib/setbit"

# Example usage of SetBit Ruby SDK

# Initialize the client
begin
  client = SetBit::Client.new(
    api_key: "pk_your_api_key_here", # Replace with your actual API key
    tags: { env: "development", app: "example" }
  )
  puts "✅ SetBit client initialized successfully"
  puts "   Loaded #{client.instance_variable_get(:@flags_cache).size} flags\n\n"
rescue SetBit::AuthError
  puts "❌ Invalid API key!"
  exit 1
rescue SetBit::Error => e
  puts "❌ Failed to initialize SetBit: #{e.message}"
  exit 1
end

# Example 1: Boolean Flag
puts "=" * 50
puts "Example 1: Boolean Flag"
puts "=" * 50

flag_name = "example-boolean-flag"
is_enabled = client.enabled?(flag_name)
puts "Flag '#{flag_name}' is #{is_enabled ? 'enabled ✅' : 'disabled ❌'}"

if is_enabled
  puts "  → Showing new feature!"
else
  puts "  → Showing old feature"
end
puts

# Example 2: A/B Test Experiment
puts "=" * 50
puts "Example 2: A/B Test Experiment"
puts "=" * 50

experiment_name = "pricing-experiment"
variant = client.variant(experiment_name)
puts "User assigned to variant: '#{variant}'"

price = case variant
        when "variant_a"
          99
        when "variant_b"
          149
        else
          129 # control
        end

puts "  → Showing price: $#{price} (#{variant.capitalize})"
puts

# Example 3: Conversion Tracking
puts "=" * 50
puts "Example 3: Conversion Tracking"
puts "=" * 50

puts "Tracking conversion event..."
client.track(
  "example_conversion",
  flag_name: experiment_name,
  metadata: {
    variant: variant,
    price: price,
    user_type: "demo"
  }
)
puts "✅ Conversion tracked successfully"
puts

# Example 4: Using Default Values
puts "=" * 50
puts "Example 4: Using Default Values"
puts "=" * 50

# Flag that doesn't exist
result = client.enabled?("nonexistent-flag", default: true)
puts "Nonexistent flag with default=true: #{result}"

result = client.enabled?("nonexistent-flag", default: false)
puts "Nonexistent flag with default=false: #{result}"

variant = client.variant("nonexistent-experiment", default: "custom-default")
puts "Nonexistent experiment with custom default: #{variant}"
puts

# Example 5: Manual Refresh
puts "=" * 50
puts "Example 5: Manual Refresh"
puts "=" * 50

puts "Refreshing flags from API..."
begin
  client.refresh
  puts "✅ Refreshed #{client.instance_variable_get(:@flags_cache).size} flags"
rescue SetBit::Error => e
  puts "❌ Failed to refresh: #{e.message}"
end
puts

puts "=" * 50
puts "Examples completed!"
puts "=" * 50
