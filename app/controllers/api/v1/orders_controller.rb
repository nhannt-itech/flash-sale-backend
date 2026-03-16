class Api::V1::OrdersController < ApplicationController
  def create
    service = Orders::CheckoutService.new(
      order_params[:product_id],
      order_params[:customer_name]
    )

    result = service.call

    if result[:success]
      render json: {
        message: "Order placed successfully",
        data: result[:data]
      }, status: :created
    else
      render json: {
        error: result[:error]
      }, status: :unprocessable_entity
    end
  end

  private

  def order_params
    params.require(:order).permit(:product_id, :customer_name)
  end
end
