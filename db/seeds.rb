# frozen_string_literal: true

# Idempotent: safe to run multiple times. Inserts time-series prices only when a pair has none yet.

%w[BTC-USDT ETH-USDT XRP-USDT].each do |symbol|
  TradingPair.find_or_create_by!(symbol: symbol)
end

TradingPair.find_each do |pair|
  next if pair.crypto_prices.exists?

  72.times do |i|
    pair.crypto_prices.create!(
      price: CryptoPrices::RandomPrice.call(pair),
      recorded_at: i.hours.ago + rand(0..3599).seconds
    )
  end
end

puts "Seeded #{TradingPair.count} trading pairs and #{CryptoPrice.count} crypto price points."
