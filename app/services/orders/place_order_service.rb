module Orders
  class PlaceOrderService < BaseService
    include ServiceResponder

    LOCK_TTL = 5_000

    def initialize(params)
      @params = params
    end

    def call
      user    = User.find_or_create_by!(identifier: @params[:email])
      product = Product.find_by!(id: @params[:product_id])

      Redlock::Client.new([ REDIS_LOCK ]).lock(lock_key, LOCK_TTL, retry_count: 10, retry_delay: 200) do |acquired|
        return failure([ "Inventory is currently being updated. Please retry." ], status: :conflict) unless acquired

        order = ActiveRecord::Base.transaction do
          ::Stocks::ReserveService.call(product, @params[:quantity])
          ::Orders::CreateRecordService.call(@params, user: user)
        end

        return success(order, status: :created)
      end
    end

    private

    def lock_key = "lock:stock:Product:#{@params[:product_id]}"
  end
end
