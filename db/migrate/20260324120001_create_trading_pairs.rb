# frozen_string_literal: true

class CreateTradingPairs < ActiveRecord::Migration[8.1]
  def change
    create_table :trading_pairs do |t|
      t.string :symbol, null: false

      t.timestamps
    end

    add_index :trading_pairs, :symbol, unique: true
  end
end
