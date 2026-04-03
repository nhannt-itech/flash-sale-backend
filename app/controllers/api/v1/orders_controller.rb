# frozen_string_literal: true

module Api
  module V1
    class OrdersController < ApplicationController

      include Idempotentable

      before_action :validate_idempotency_key!, only: :create

      def create
        order_params = validate_with!(Orders::CreateContract)

        result = with_idempotency(prefix: 'create-orders') do
          ::Orders::PlaceOrderService.call(order_params)
        end

        render_result(result, blueprint: OrderBlueprint)
      end

    end
  end
end
