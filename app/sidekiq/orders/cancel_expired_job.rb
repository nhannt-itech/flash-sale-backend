# frozen_string_literal: true

module Orders
  class CancelExpiredJob

    include Sidekiq::Job

    RETRY_DELAY = 5 # seconds

    sidekiq_options queue: 'critical', retry: 5
    sidekiq_retry_in do |count, exception|
      exception.is_a?(ActiveRecord::StaleObjectError) ? RETRY_DELAY * (count + 1) : :default
    end

    def perform(order_id)
      order = Order.pending.to_be_expired.find_by(id: order_id)

      return if order.blank?

      item  = order.order_item
      stock = item.product.stock

      Order.transaction do
        order.update!(status: :cancelled)
        stock.increment!(:quantity, item.quantity) # rubocop:disable Rails/SkipsModelValidations
      end
    end

  end
end
