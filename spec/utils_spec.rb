# frozen_string_literal: true

require "spec_helper"

RSpec.describe SetBit::Utils do
  describe ".select_variant" do
    it "returns control for empty variants" do
      expect(described_class.select_variant({})).to eq("control")
      expect(described_class.select_variant(nil)).to eq("control")
    end

    it "selects variants based on weight" do
      variants = {
        "control" => { "weight" => 50 },
        "variant_a" => { "weight" => 50 }
      }

      results = 100.times.map { described_class.select_variant(variants) }

      expect(results).to include("control")
      expect(results).to include("variant_a")
    end

    it "respects weight distribution" do
      variants = {
        "control" => { "weight" => 90 },
        "variant_a" => { "weight" => 10 }
      }

      results = 1000.times.map { described_class.select_variant(variants) }
      control_count = results.count("control")
      variant_count = results.count("variant_a")

      # Control should appear roughly 9x more than variant_a
      expect(control_count).to be > variant_count
      expect(control_count.to_f / results.size).to be > 0.7
    end

    it "handles three-way splits" do
      variants = {
        "control" => { "weight" => 34 },
        "variant_a" => { "weight" => 33 },
        "variant_b" => { "weight" => 33 }
      }

      results = 1000.times.map { described_class.select_variant(variants) }

      expect(results.uniq.sort).to eq(%w[control variant_a variant_b])

      # Each should be roughly equal
      %w[control variant_a variant_b].each do |variant|
        count = results.count(variant)
        expect(count).to be_between(200, 500)
      end
    end

    it "handles zero weights" do
      variants = {
        "control" => { "weight" => 0 },
        "variant_a" => { "weight" => 0 }
      }

      result = described_class.select_variant(variants)
      expect(["control", "variant_a"]).to include(result)
    end

    it "handles missing weight key" do
      variants = {
        "control" => {},
        "variant_a" => { "weight" => 100 }
      }

      results = 100.times.map { described_class.select_variant(variants) }
      expect(results).to include("variant_a")
    end
  end
end
