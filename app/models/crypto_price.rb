# frozen_string_literal: true

class CryptoPrice < ApplicationRecord
  belongs_to :trading_pair

  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :recorded_at, presence: true

  scope :chronological, -> { order(recorded_at: :asc) }
  scope :recent_first, -> { order(recorded_at: :desc) }

  def self.latest_for_pair(trading_pair)
    where(trading_pair: trading_pair).recent_first.first
  end

  def as_json(_options = {})
    {
      id: id,
      trading_pair_id: trading_pair_id,
      price: price.to_s("F"),
      recorded_at: recorded_at.iso8601(3),
      created_at: created_at.iso8601(3),
      updated_at: updated_at.iso8601(3)
    }
  end
end
