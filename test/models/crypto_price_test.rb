# frozen_string_literal: true

require "test_helper"

class CryptoPriceTest < ActiveSupport::TestCase
  setup do
    @pair = TradingPair.create!(symbol: "BTC-USDT")
  end

  test "requires positive price" do
    price = CryptoPrice.new(trading_pair: @pair, price: -1, recorded_at: Time.current)
    assert_not price.valid?
  end

  test "latest_for_pair returns most recent by recorded_at" do
    older = @pair.crypto_prices.create!(price: 50_000, recorded_at: 2.hours.ago)
    newer = @pair.crypto_prices.create!(price: 51_000, recorded_at: 1.hour.ago)

    assert_equal newer, CryptoPrice.latest_for_pair(@pair)
    assert_not_equal older, CryptoPrice.latest_for_pair(@pair)
  end
end
