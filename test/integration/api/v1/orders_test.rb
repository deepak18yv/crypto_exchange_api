# frozen_string_literal: true

require "test_helper"

class Api::V1::OrdersTest < ActionDispatch::IntegrationTest
  setup do
    @pair = TradingPair.create!(symbol: "BTC-USDT")
  end

  test "GET index lists only open orders" do
    open_o = Order.create!(trading_pair: @pair, quantity: 1, status: :open)
    Order.create!(trading_pair: @pair, quantity: 1, status: :accepted)

    get api_v1_orders_url, as: :json
    assert_response :success
    body = JSON.parse(response.body)["orders"]
    assert_equal 1, body.size
    assert_equal open_o.id, body.first["id"]
  end

  test "POST create market order" do
    assert_difference -> { Order.count }, +1 do
      post api_v1_orders_url,
        params: {
          order: {
            trading_pair_id: @pair.id,
            quantity: "0.25",
            order_type: "market"
          }
        },
        as: :json
    end
    assert_response :created
    json = JSON.parse(response.body)["order"]
    assert_equal "market", json["order_type"]
    assert_equal "open", json["status"]
    assert_equal "BTC-USDT", json["instrument"]
    assert_equal "0.25", json["quantity"]
  end

  test "POST create rejects non-market order_type" do
    post api_v1_orders_url,
      params: {
        order: {
          trading_pair_id: @pair.id,
          quantity: "1",
          order_type: "limit"
        }
      },
      as: :json
    assert_response :unprocessable_entity
  end

  test "GET show" do
    order = Order.create!(trading_pair: @pair, quantity: 2)

    get api_v1_order_url(order), as: :json
    assert_response :success
    assert_equal order.id, JSON.parse(response.body)["order"]["id"]
  end

  test "PATCH update accepts order from open" do
    order = Order.create!(trading_pair: @pair, quantity: 1)

    patch api_v1_order_url(order),
      params: { order: { status: "accepted" } },
      as: :json
    assert_response :success
    assert_equal "accepted", JSON.parse(response.body)["order"]["status"]
    assert_equal "accepted", order.reload.status
  end

  test "PATCH update rejects order from open" do
    order = Order.create!(trading_pair: @pair, quantity: 1)

    patch api_v1_order_url(order),
      params: { order: { status: "rejected" } },
      as: :json
    assert_response :success
    assert_equal "rejected", order.reload.status
  end

  test "PATCH update cannot change from accepted" do
    order = Order.create!(trading_pair: @pair, quantity: 1, status: :accepted)

    patch api_v1_order_url(order),
      params: { order: { status: "rejected" } },
      as: :json
    assert_response :unprocessable_entity
  end

  test "GET unknown order returns 404" do
    get api_v1_order_url(999_999), as: :json
    assert_response :not_found
  end
end
