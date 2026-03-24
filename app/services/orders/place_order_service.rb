module Orders
  class PlaceOrderService < BaseService
    include ServiceResponder
    include Lockable

    def initialize(params)
      @params = params
    end

    def call
      user     = User.find_or_create_by!(identifier: @params[:email])
      product  = Product.find_by!(id: @params[:product_id])
      quantity = @params[:quantity]

      order = with_distributed_lock(lock_key) do
        ActiveRecord::Base.transaction do
          ::Stocks::ReserveService.call(product, quantity)
          ::Orders::CreateRecordService.call(@params, user: user)
        end
      end

      success(order, status: :created)
    rescue LockAcquisitionError
      failure([ "High traffic on this item. Please refresh or try again shortly." ], status: :conflict)
    end

    private

    def lock_key = "LockStock:Product:#{@params[:product_id]}"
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
