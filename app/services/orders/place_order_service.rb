# frozen_string_literal: true

module Orders
  class PlaceOrderService < BaseService
    include ServiceResponder
    include Lockable

    ERR = {
      PRICE_CHANGED: [ "Product price has changed. Please refresh the page." ],
      OUT_OF_STOCK:  [ "Insufficient stock." ],
      HIGH_TRAFFIC:  [ "High traffic on this item. Please try again shortly." ]
    }.freeze

    def initialize(params)
      @params = params
    end

    def call
      return validation_errors if validation_errors

      user = User.find_or_create_by!(identifier: @params[:email])

      order = with_distributed_lock(lock_key) do
        ActiveRecord::Base.transaction do
          # Support for demontration
          sleep @params[:high_load] if @params[:high_load]

          ::Stocks::ReserveService.call(product, @params[:quantity])
          ::Orders::CreateRecordService.call(@params, user: user)
        end
      end

      Orders::CancelExpiredJob.perform_in(Orders::EXPIRY, order.id)

      success(order, status: :created)
    rescue LockAcquisitionError
      failure(ERR[:HIGH_TRAFFIC], status: :conflict)
    rescue ::Stocks::ReserveService::InsufficientStockError
      failure(ERR[:OUT_OF_STOCK], status: :unprocessable_entity)
    end

    private

    def validation_errors
      return failure(ERR[:PRICE_CHANGED], status: :unprocessable_entity) if price_changed?
      return failure(ERR[:OUT_OF_STOCK], status: :unprocessable_entity) if out_of_stock?

      nil
    end

    def lock_key       = "LockStock:Product:#{@params[:product_id]}"
    def product        = @product ||= Product.find(@params[:product_id])
    def price_changed? = product.price.to_d    != @params[:unit_price].to_d
    def out_of_stock?  = product.stock.quantity < @params[:quantity].to_i
  end
end

# Archive: Ideas how to lock multiples items for an orders
#
# module Orders
#   class PlaceOrderService < BaseService
#     include ServiceResponder
#     include Lockable

#     def initialize(params)
#       @params = params
#     end

#     def call
#       user      = User.find_or_create_by!(identifier: @params[:email])
#       items     = @params[:items]
#       lock_keys = lock_keys_for(items)

#       order = with_multi_distributed_lock(lock_keys) do
#         ActiveRecord::Base.transaction do
#           reserve_stock!(items)
#           ::Orders::CreateRecordService.call(@params, user: user)
#         end
#       end

#       success(order, status: :created)
#     rescue LockAcquisitionError
#       failure([ "Inventory is currently being updated. Please retry." ], status: :conflict)
#     end

#     private

#     def lock_keys_for(items)
#       product_ids = items.map { |i| i[:product_id] }
#       Product.where(id: product_ids)
#              .order(:id)
#              .map { |p| "LockStock:Product:#{p.id}" }
#     end

#     def reserve_stock!(items)
#       items.each do |item|
#         product = products.find { |p| p.id == item[:product_id].to_i }
#         ::Stocks::ReserveService.call(product, item[:quantity])
#       end
#     end
#   end
# end
