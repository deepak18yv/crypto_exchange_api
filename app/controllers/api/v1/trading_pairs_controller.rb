# frozen_string_literal: true

module Api
  module V1
    class TradingPairsController < ApplicationController
      before_action :set_trading_pair, only: [ :show, :update, :destroy, :latest_price, :random_price ]

      def index
        pairs = TradingPair.order(:symbol)
        render json: { trading_pairs: pairs.map(&:as_json) }
      end

      def show
        render json: { trading_pair: @trading_pair.as_json }
      end

      def create
        pair = TradingPair.new(trading_pair_params)
        if pair.save
          render json: { trading_pair: pair.as_json }, status: :created
        else
          render json: { errors: pair.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @trading_pair.update(trading_pair_params)
          render json: { trading_pair: @trading_pair.as_json }
        else
          render json: { errors: @trading_pair.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        if @trading_pair.destroy
          head :no_content
        else
          render json: { errors: @trading_pair.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def latest_price
        latest = CryptoPrice.latest_for_pair(@trading_pair)
        render json: { crypto_price: latest&.as_json }
      end

      def random_price
        record = @trading_pair.crypto_prices.create!(
          price: CryptoPrices::RandomPrice.call(@trading_pair),
          recorded_at: Time.current
        )
        render json: { crypto_price: record.as_json }, status: :created
      rescue ActiveRecord::RecordInvalid => e
        render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
      end

      private

      def set_trading_pair
        @trading_pair = TradingPair.find(params[:id])
      end

      def trading_pair_params
        params.require(:trading_pair).permit(:symbol)
      end
    end
  end
end
