module Orders
  class CheckoutService
    def initialize(product_id, customer_name)
      @product_id = product_id
      @customer_name = customer_name
    end

    def call
      ActiveRecord::Base.transaction do
        product = Product.lock.find(@product_id)

        if product.stock > 0
          # Giảm tồn kho và tạo đơn hàng
          product.decrement!(:stock)
          order = Order.create!(
            product: product,
            customer_name: @customer_name,
            status: :completed
          )

          { success: true, data: order }
        else
          { success: false, error: "Out of stock" }
        end
      end
    rescue StandardError => e
      { success: false, error: e.message }
    end
  end
end
