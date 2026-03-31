# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_24_120003) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "crypto_prices", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "price", precision: 20, scale: 8, null: false
    t.datetime "recorded_at", null: false
    t.bigint "trading_pair_id", null: false
    t.datetime "updated_at", null: false
    t.index ["trading_pair_id", "recorded_at"], name: "index_crypto_prices_on_trading_pair_id_and_recorded_at", order: { recorded_at: :desc }
    t.index ["trading_pair_id"], name: "index_crypto_prices_on_trading_pair_id"
  end

  create_table "orders", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "order_type", default: 0, null: false
    t.decimal "quantity", precision: 20, scale: 8, null: false
    t.integer "status", default: 0, null: false
    t.bigint "trading_pair_id", null: false
    t.datetime "updated_at", null: false
    t.index ["order_type"], name: "index_orders_on_order_type"
    t.index ["status"], name: "index_orders_on_status"
    t.index ["trading_pair_id"], name: "index_orders_on_trading_pair_id"
  end

  create_table "trading_pairs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "symbol", null: false
    t.datetime "updated_at", null: false
    t.index ["symbol"], name: "index_trading_pairs_on_symbol", unique: true
  end

  add_foreign_key "crypto_prices", "trading_pairs"
  add_foreign_key "orders", "trading_pairs"
end
