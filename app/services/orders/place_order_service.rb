# frozen_string_literal: true

module Orders
  class PlaceOrderService < BaseService
    include ServiceResponder
    include Lockable

    ERROR = {
      INVALID_PRODUCT: [ "Product is not found." ],
      PRICE_CHANGED:   [ "Product price has changed. Please refresh the page." ],
      OUT_OF_STOCK:    [ "Insufficient stock." ],
      HIGH_TRAFFIC:    [ "High traffic on this item. Please try again shortly." ]
    }.freeze

    def initialize(params)
      @params   = params
      @lock_key = "lock:stock:product:#{params[:product_id]}"
    end

    def call
      validation_errors&.tap { |error_result| return error_result }

      lock_key = "lock:stock:product:#{@params[:product_id]}"

      order = with_distributed_lock!(lock_key) do
        ActiveRecord::Base.transaction do
          # Support for demontration
          sleep @params[:high_load] if @params[:high_load]

          user = Users::FindOrCreateService.call(@params[:email])

          Stocks::ReserveService.call(product, @params[:quantity])
          Orders::CreateRecordService.call(@params, user: user)
        end
      end

      Orders::CancelExpiredJob.perform_in(Order::PAYMENT_TIMEOUT, order.id)

      success(order, status: :created)
    rescue LockAcquisitionError
      failure(ERROR[:HIGH_TRAFFIC], status: :conflict)
    rescue ::Stocks::ReserveService::InsufficientStockError
      failure(ERROR[:OUT_OF_STOCK], status: :unprocessable_content)
    end

    private

    def validation_errors
      return failure(ERROR[:INVALID_PRODUCT], status: :not_found) if product.blank?
      return failure(ERROR[:PRICE_CHANGED], status: :unprocessable_content) if price_changed?
      return failure(ERROR[:OUT_OF_STOCK], status: :unprocessable_content) if out_of_stock?
      nil
    end

    def product        = @product ||= Product.find_by(id: @params[:product_id])
    def price_changed? = product.price.to_d    != @params[:unit_price].to_d
    def out_of_stock?  = product.stock.quantity < @params[:quantity].to_i
  end
end
