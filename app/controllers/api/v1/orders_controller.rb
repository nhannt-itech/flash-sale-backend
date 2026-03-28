module Api
  module V1
    class OrdersController < ApplicationController
      before_action :validate_idempotency_key!, only: :create

      def create
        order_params = validate_with!(Orders::CreateContract)

        result = IdempotentService.call(idempotency_key) do
          ::Orders::PlaceOrderService.call(order_params)
        end

        render_result(result, blueprint: OrderBlueprint)
      end

      private

      def idempotency_key = "orders:#{super}"
    end
  end
end
