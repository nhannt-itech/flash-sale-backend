module Orders
  class CreateRecordService < BaseService
    ORDER_EXPIRY = 15.minutes

    def initialize(params, user:)
      @params = params
      @user   = user
    end

    def call
      Order.create!(
        user:         @user,
        total_amount: @params[:total_amount],
        expires_at:   ORDER_EXPIRY.from_now,
        status:       :pending,
        order_items_attributes: [
          {
            product_id: @params[:product_id],
            quantity:   @params[:quantity],
            unit_price: @params[:unit_price]
          }
        ]
      )
    end
  end
end
