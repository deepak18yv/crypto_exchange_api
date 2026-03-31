# frozen_string_literal: true

require "test_helper"

class Api::V1::TradingPairsTest < ActionDispatch::IntegrationTest
  setup do
    @pair = TradingPair.create!(symbol: "BTC-USDT")
  end

  test "GET index returns trading pairs" do
    get api_v1_trading_pairs_url, as: :json
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal 1, body["trading_pairs"].size
    assert_equal "BTC-USDT", body["trading_pairs"].first["symbol"]
  end

  test "GET show returns one pair" do
    get api_v1_trading_pair_url(@pair), as: :json
    assert_response :success
    assert_equal "BTC-USDT", JSON.parse(response.body)["trading_pair"]["symbol"]
  end

  test "POST create" do
    assert_difference -> { TradingPair.count }, +1 do
      post api_v1_trading_pairs_url,
        params: { trading_pair: { symbol: "ETH-USDT" } },
        as: :json
    end
    assert_response :created
    assert_equal "ETH-USDT", JSON.parse(response.body)["trading_pair"]["symbol"]
  end

  test "POST create with invalid symbol" do
    post api_v1_trading_pairs_url,
      params: { trading_pair: { symbol: "bad" } },
      as: :json
    assert_response :unprocessable_entity
  end

  test "PATCH update" do
    patch api_v1_trading_pair_url(@pair),
      params: { trading_pair: { symbol: "XRP-USDT" } },
      as: :json
    assert_response :success
    assert_equal "XRP-USDT", @pair.reload.symbol
  end

  test "DELETE destroy" do
    assert_difference -> { TradingPair.count }, -1 do
      delete api_v1_trading_pair_url(@pair), as: :json
    end
    assert_response :no_content
  end

  test "DELETE destroy is blocked when orders exist" do
    Order.create!(trading_pair: @pair, quantity: 1)
    assert_no_difference -> { TradingPair.count } do
      delete api_v1_trading_pair_url(@pair), as: :json
    end
    assert_response :unprocessable_entity
  end

  test "GET latest_price returns null when empty" do
    get latest_price_api_v1_trading_pair_url(@pair), as: :json
    assert_response :success
    assert_nil JSON.parse(response.body)["crypto_price"]
  end

  test "GET latest_price returns newest row" do
    @pair.crypto_prices.create!(price: 40_000, recorded_at: 2.hours.ago)
    newer = @pair.crypto_prices.create!(price: 41_000, recorded_at: 1.hour.ago)

    get latest_price_api_v1_trading_pair_url(@pair), as: :json
    assert_response :success
    body = JSON.parse(response.body)["crypto_price"]
    assert_equal newer.id, body["id"]
    assert_equal "41000.0", body["price"]
  end

  test "POST random_price appends a price" do
    assert_difference -> { @pair.crypto_prices.count }, +1 do
      post random_price_api_v1_trading_pair_url(@pair), as: :json
    end
    assert_response :created
    price = JSON.parse(response.body)["crypto_price"]["price"].to_f
    assert_operator price, :>, 0
  end

  test "GET unknown id returns 404" do
    get api_v1_trading_pair_url(999_999), as: :json
    assert_response :not_found
  end
end
