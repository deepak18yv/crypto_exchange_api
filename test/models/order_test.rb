# frozen_string_literal: true

require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @pair = TradingPair.create!(symbol: "ETH-USDT")
  end

  test "defaults to market and open" do
    order = Order.create!(trading_pair: @pair, quantity: 1.5)
    assert order.market?
    assert order.open?
  end

  test "quantity must be positive" do
    order = Order.new(trading_pair: @pair, quantity: 0)
    assert_not order.valid?
  end

  test "back office can only move open to accepted or rejected" do
    order = Order.create!(trading_pair: @pair, quantity: 1)
    assert order.update(status: :accepted)

    order.reload
    order.status = :rejected
    assert_not order.valid?
  end
end
