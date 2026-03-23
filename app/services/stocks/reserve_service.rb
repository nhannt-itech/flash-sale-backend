module Stocks
  class ReserveService < BaseService
    class InsufficientStockError < StandardError; end

    def initialize(storable, quantity)
      @storable = storable
      @quantity = quantity.to_i
    end

    def call
      stock = Stock.find_by!(storable: @storable)

      if stock.quantity < @quantity
        raise InsufficientStockError, "Insufficient stock for #{@storable.class.name} ID: #{@storable.id}"
      end

      stock.update!(quantity: stock.quantity - @quantity)
    end
  end
end
