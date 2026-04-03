# frozen_string_literal: true

module Orders
  class CreateRecordService < BaseService

    def initialize(params, user:)
      @params = params
      @user   = user
    end

    def call
      Order.create!(
        user:                  @user,
        total_amount:          @params[:total_amount],
        expires_at:            Order::PAYMENT_TIMEOUT.from_now,
        status:                :pending,
        order_item_attributes: {
          product_id: @params[:product_id],
          quantity:   @params[:quantity],
          unit_price: @params[:unit_price],
        },
      )
    end

  end
end
