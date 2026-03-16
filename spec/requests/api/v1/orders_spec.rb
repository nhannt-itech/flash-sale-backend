require 'swagger_helper'

RSpec.describe 'api/v1/orders', type: :request do
  path '/api/v1/orders' do
    post('create order') do
      tags 'Orders'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :order, in: :body, schema: {
        type: :object,
        properties: {
          product_id: { type: :integer },
          customer_name: { type: :string }
        },
        required: %w[product_id customer_name]
      }

      response(201, 'successful') do
        let(:product) { Product.create!(name: 'iPhone 15', stock: 10, price: 1000) }
        let(:order) { { product_id: product.id, customer_name: 'Nhan Nguyen' } }

        run_test!
      end

      response(422, 'invalid request or out of stock') do
        let(:product) { Product.create!(name: 'Sold Out', stock: 0, price: 500) }
        let(:order) { { product_id: product.id, customer_name: 'Nhan Nguyen' } }

        run_test!
      end
    end
  end
end
