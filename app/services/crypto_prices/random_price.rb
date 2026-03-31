# frozen_string_literal: true

module CryptoPrices
  # Generates a random last-trade style price per known pair symbol.
  # Ranges are loosely aligned with typical USDT spot bands (not live feeds).
  class RandomPrice
    RANGES = {
      "BTC-USDT" => 40_000.0..95_000.0,
      "ETH-USDT" => 1_800.0..4_800.0,
      "XRP-USDT" => 0.40..3.50
    }.freeze

    class << self
      def call(trading_pair)
        symbol = trading_pair.symbol
        range = RANGES.fetch(symbol) { 1.0..100.0 }
        rand(range).round(8)
      end
    end
  end
end
