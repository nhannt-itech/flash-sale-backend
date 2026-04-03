# frozen_string_literal: true

module Api
  module V1
    module Orders
      class CreateContract < Dry::Validation::Contract

        params do
          required(:product_id).filled(:integer)
          required(:quantity).filled(:integer, gt?: 0)
          required(:email).filled(:string)
          required(:unit_price).filled(:decimal, gt?: 0)
          required(:total_amount).filled(:decimal, gt?: 0)

          # Support for demontration
          optional(:high_load).filled(:integer)
        end

        rule(:quantity) do
          key.failure('cannot exceed 5 items per order') if value > 5
        end

        rule(:total_amount, :unit_price, :quantity) do
          if values[:total_amount] != (values[:unit_price] * values[:quantity])
            key.failure('total_amount must equal unit_price * quantity')
          end
        end

      end
    end
  end
end
