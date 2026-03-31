# frozen_string_literal: true

class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :trading_pair, null: false, foreign_key: true
      t.decimal :quantity, precision: 20, scale: 8, null: false
      t.integer :order_type, null: false, default: 0
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :orders, :status
    add_index :orders, :order_type
  end
end
