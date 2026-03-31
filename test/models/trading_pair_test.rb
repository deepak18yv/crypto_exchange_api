# frozen_string_literal: true

require "test_helper"

class TradingPairTest < ActiveSupport::TestCase
  test "valid with canonical symbol" do
    pair = TradingPair.new(symbol: "btc-usdt")
    assert pair.valid?
    assert_equal "BTC-USDT", pair.symbol
  end

  test "rejects invalid symbol format" do
    pair = TradingPair.new(symbol: "invalid")
    assert_not pair.valid?
  end

  test "symbol uniqueness" do
    TradingPair.create!(symbol: "BTC-USDT")
    dup = TradingPair.new(symbol: "btc-usdt")
    assert_not dup.valid?
  end
end
