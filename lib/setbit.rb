# frozen_string_literal: true

require_relative "setbit/version"
require_relative "setbit/errors"
require_relative "setbit/utils"
require_relative "setbit/client"

# SetBit Ruby SDK
#
# Simple feature flag and A/B testing client for SetBit.
#
# @example
#   client = SetBit::Client.new(
#     api_key: "pk_abc123",
#     tags: { env: "production", app: "web" }
#   )
#
#   if client.enabled?("new-feature")
#     show_new_feature
#   end
module SetBit
end
