# frozen_string_literal: true

module Api
  module V1
    class OrdersController < ApplicationController
      before_action :set_order, only: [ :show, :update ]

      def index
        orders = Order.open_orders.includes(:trading_pair).order(created_at: :desc)
        render json: { orders: orders.map(&:as_json) }
      end

      def show
        render json: { order: @order.as_json }
      end

      def create
        order = Order.new(order_create_params)
        order.order_type ||= :market

        if order.save
          render json: { order: order.as_json }, status: :created
        else
          render json: { errors: order.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @order.update(order_update_params)
          render json: { order: @order.as_json }
        else
          render json: { errors: @order.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_order
        @order = Order.includes(:trading_pair).find(params[:id])
      end

      def order_create_params
        params.require(:order).permit(:trading_pair_id, :quantity, :order_type)
      end

      def order_update_params
        params.require(:order).permit(:status)
      end
    end
  end
end
