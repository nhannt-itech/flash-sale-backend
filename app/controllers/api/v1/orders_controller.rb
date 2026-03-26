module Api
  module V1
    class OrdersController < ApplicationController
      before_action :validate_idempotency_key!, only: :create

      def create
        order_params = validate_with!(Orders::CreateContract)

        ::Orders::PlaceOrderService.call(order_params)

        render_result(result, blueprint: OrderBlueprint)
      end

      private

      def idempotency_key = "orders:#{request.headers['X-Idempotency-Key']}"
    end
  end
end
