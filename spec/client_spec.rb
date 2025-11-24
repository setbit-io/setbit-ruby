# frozen_string_literal: true

require "spec_helper"

RSpec.describe SetBit::Client do
  let(:api_key) { "test_api_key" }
  let(:mock_flags) do
    {
      "simple-flag" => {
        "enabled" => true,
        "type" => "boolean",
        "tags" => { "env" => "production" }
      },
      "disabled-flag" => {
        "enabled" => false,
        "type" => "boolean",
        "tags" => { "env" => "production" }
      },
      "experiment-flag" => {
        "enabled" => true,
        "type" => "experiment",
        "variants" => {
          "control" => { "weight" => 50 },
          "variant_a" => { "weight" => 50 }
        },
        "tags" => { "env" => "production" }
      }
    }
  end

  before do
    stub_request(:get, "https://flags.setbit.io/api/sdk/flags")
      .with(query: hash_including("key" => api_key))
      .to_return(status: 200, body: mock_flags.to_json, headers: { "Content-Type" => "application/json" })
  end

  describe "#initialize" do
    it "requires an API key" do
      expect { SetBit::Client.new(api_key: "") }.to raise_error(SetBit::Error, "API key is required")
    end

    it "fetches flags on initialization" do
      client = SetBit::Client.new(api_key: api_key)
      expect(client.instance_variable_get(:@flags_cache)).to eq(mock_flags)
    end

    it "raises AuthError on 401" do
      stub_request(:get, "https://flags.setbit.io/api/sdk/flags")
        .to_return(status: 401)

      expect { SetBit::Client.new(api_key: "invalid") }.to raise_error(SetBit::AuthError)
    end

    it "accepts custom base_url" do
      stub_request(:get, "http://localhost:5000/api/sdk/flags")
        .with(query: hash_including("key" => api_key))
        .to_return(status: 200, body: mock_flags.to_json)

      client = SetBit::Client.new(api_key: api_key, base_url: "http://localhost:5000")
      expect(client.base_url).to eq("http://localhost:5000")
    end

    it "accepts tags" do
      client = SetBit::Client.new(api_key: api_key, tags: { env: "production", app: "web" })
      expect(client.tags).to eq({ env: "production", app: "web" })
    end
  end

  describe "#enabled?" do
    let(:client) { SetBit::Client.new(api_key: api_key) }

    it "returns true for enabled flags" do
      expect(client.enabled?("simple-flag")).to be true
    end

    it "returns false for disabled flags" do
      expect(client.enabled?("disabled-flag")).to be false
    end

    it "returns default for missing flags" do
      expect(client.enabled?("nonexistent-flag", default: true)).to be true
      expect(client.enabled?("nonexistent-flag", default: false)).to be false
      expect(client.enabled?("nonexistent-flag")).to be false
    end

    it "returns false for experiment flags" do
      expect(client.enabled?("experiment-flag")).to be false
    end
  end

  describe "#variant" do
    let(:client) { SetBit::Client.new(api_key: api_key) }

    it "returns a variant for experiments" do
      variant = client.variant("experiment-flag")
      expect(["control", "variant_a"]).to include(variant)
    end

    it "returns default for missing flags" do
      expect(client.variant("nonexistent-flag")).to eq("control")
      expect(client.variant("nonexistent-flag", default: "custom")).to eq("custom")
    end

    it "returns default for disabled flags" do
      expect(client.variant("disabled-flag")).to eq("control")
    end

    it "returns default for non-experiment flags" do
      expect(client.variant("simple-flag")).to eq("control")
    end
  end

  describe "#track" do
    let(:client) { SetBit::Client.new(api_key: api_key, tags: { env: "production" }) }

    before do
      stub_request(:post, "https://flags.setbit.io/api/events")
        .to_return(status: 200)
    end

    it "sends tracking event" do
      client.track("purchase", flag_name: "test-flag", metadata: { amount: 99.99 })

      expect(WebMock).to have_requested(:post, "https://flags.setbit.io/api/events")
        .with { |req|
          body = JSON.parse(req.body)
          body["event"] == "conversion" &&
            body["event_name"] == "purchase" &&
            body["flag_name"] == "test-flag" &&
            body["metadata"]["amount"] == 99.99 &&
            body["tags"]["env"] == "production"
        }
    end

    it "doesn't raise on API errors" do
      stub_request(:post, "https://flags.setbit.io/api/events")
        .to_return(status: 500)

      expect { client.track("purchase") }.not_to raise_error
    end

    it "doesn't raise on network errors" do
      stub_request(:post, "https://flags.setbit.io/api/events")
        .to_raise(StandardError.new("Network error"))

      expect { client.track("purchase") }.not_to raise_error
    end
  end

  describe "#refresh" do
    let(:client) { SetBit::Client.new(api_key: api_key) }

    it "updates the flags cache" do
      new_flags = { "new-flag" => { "enabled" => true, "type" => "boolean" } }

      stub_request(:get, "https://flags.setbit.io/api/sdk/flags")
        .with(query: hash_including("key" => api_key))
        .to_return(status: 200, body: new_flags.to_json)

      client.refresh

      expect(client.instance_variable_get(:@flags_cache)).to eq(new_flags)
    end

    it "raises AuthError on 401" do
      stub_request(:get, "https://flags.setbit.io/api/sdk/flags")
        .to_return(status: 401)

      expect { client.refresh }.to raise_error(SetBit::AuthError)
    end

    it "raises APIError on other errors" do
      stub_request(:get, "https://flags.setbit.io/api/sdk/flags")
        .to_return(status: 500)

      expect { client.refresh }.to raise_error(SetBit::APIError)
    end
  end
end
