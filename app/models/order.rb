# frozen_string_literal: true

class Order < ApplicationRecord
  belongs_to :trading_pair

  enum :order_type, { market: 0 }, validate: true
  enum :status, { open: 0, accepted: 1, rejected: 2 }, validate: true

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validate :back_office_status_transition, if: :should_validate_status_transition?

  scope :open_orders, -> { where(status: :open) }

  def as_json(_options = {})
    {
      id: id,
      trading_pair_id: trading_pair_id,
      instrument: trading_pair.symbol,
      quantity: quantity.to_s("F"),
      order_type: order_type,
      status: status,
      created_at: created_at.iso8601(3),
      updated_at: updated_at.iso8601(3)
    }
  end

  private

  def should_validate_status_transition?
    persisted? && will_save_change_to_status?
  end

  def back_office_status_transition
    unless open_status?(status_was)
      errors.add(:status, "cannot change after processing")
      return
    end

    unless accepted? || rejected?
      errors.add(:status, "must be accepted or rejected")
    end
  end

  def open_status?(value)
    return false if value.nil?

    value == Order.statuses["open"] || value.to_s == "open"
  end
end
