# frozen_string_literal: true

module Stocks
  class ReserveService < BaseService

    class InsufficientStockError < StandardError; end

    def initialize(storable, quantity)
      @storable = storable
      @quantity = quantity.to_i
    end

    def call
      stock = Stock.find_by!(storable: @storable)

      raise InsufficientStockError if stock.quantity < @quantity

      stock.update!(quantity: stock.quantity - @quantity)
    end

  end
end
