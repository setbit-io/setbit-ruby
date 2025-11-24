# frozen_string_literal: true

module SetBit
  # Base error class for SetBit SDK
  class Error < StandardError; end

  # Raised when API key is invalid
  class AuthError < Error; end

  # Raised when API request fails
  class APIError < Error; end
end
