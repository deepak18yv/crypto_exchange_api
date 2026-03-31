# frozen_string_literal: true

class CreateCryptoPrices < ActiveRecord::Migration[8.1]
  def change
    create_table :crypto_prices do |t|
      t.references :trading_pair, null: false, foreign_key: true
      t.decimal :price, precision: 20, scale: 8, null: false
      t.datetime :recorded_at, null: false

      t.timestamps
    end

    add_index :crypto_prices, [ :trading_pair_id, :recorded_at ], order: { recorded_at: :desc }
  end
end
