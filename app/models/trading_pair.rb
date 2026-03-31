# frozen_string_literal: true

class TradingPair < ApplicationRecord
  SYMBOL_PATTERN = /\A[A-Z0-9]+-[A-Z0-9]+\z/

  has_many :crypto_prices, dependent: :destroy
  has_many :orders, dependent: :restrict_with_error

  validates :symbol, presence: true, uniqueness: { case_sensitive: false },
    format: { with: SYMBOL_PATTERN, message: "must look like BASE-QUOTE (e.g. BTC-USDT)" }
  before_validation :normalize_symbol

  def as_json(_options = {})
    {
      id: id,
      symbol: symbol,
      created_at: created_at&.iso8601(3),
      updated_at: updated_at&.iso8601(3)
    }
  end

  private

  def normalize_symbol
    self.symbol = symbol.to_s.strip.upcase if symbol.present?
  end
end
