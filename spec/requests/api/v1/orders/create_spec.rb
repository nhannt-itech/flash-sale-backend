# frozen_string_literal: true

require 'swagger_helper'

describe 'Api::V1::Orders', type: :request do
  let(:user)       { create(:user) }
  let(:product)    { create(:product, :with_stock, price: 19.99) }
  let(:valid_body) do
    { quantity: 2, email: user.identifier, product_id: product.id, unit_price: product.price,
   total_amount: product.price * 2 }
  end

  path '/api/v1/orders' do
    post 'Creates an order' do
      tags 'Orders'
      consumes 'application/json'
      produces 'application/json'

      parameter name: 'Idempotency-Key', in: :header, type: :string, required: true,
                description: 'Unique UUID per logical request'

      parameter name: :body, in: :body, required: true, schema: {
        type:       :object,
        required:   %w[quantity email product_id unit_price total_amount],
        properties: {
          quantity:     { type: :integer, example: 2 },
          email:        { type: :string, example: 'customer@example.com' },
          product_id:   { type: :integer, example: 1 },
          unit_price:   { type: :string, format: 'decimal', example: '19.99' },
          total_amount: { type: :string, format: 'decimal', example: '39.98' },
        },
      }

      response '201', 'order created successfully' do
        schema type:       :object,
               required:   %w[id status total_amount],
               properties: {
                 id:           { type: :integer, example: 1 },
                 status:       { type: :string, example: 'pending' },
                 total_amount: { type: :string, example: '39.98' },
               }

        let(:'Idempotency-Key') { SecureRandom.uuid } # rubocop:disable RSpec/VariableName
        let(:body) { valid_body }

        run_test! do
          expect(response.parsed_body['status']).to eq('pending')
          expect(response.parsed_body['total_amount']).to eq('39.98')
        end
      end

      response '400', 'missing Idempotency-Key header' do
        schema type:       :object,
               required:   %w[errors],
               properties: { errors: { type:  :array,
                                       items: { type: :string, example: 'Idempotency-Key header is required' } } }

        let(:'Idempotency-Key') { nil } # rubocop:disable RSpec/VariableName
        let(:body) { valid_body }

        run_test! do
          expect(response.parsed_body['errors']).to include('Idempotency-Key header is required')
        end
      end

      response '422', 'invalid request params' do
        schema type:       :object,
               required:   %w[errors],
               properties: { errors: { type: :object, example: { quantity: ['must be greater than 0'] } } }

        let(:'Idempotency-Key') { SecureRandom.uuid } # rubocop:disable RSpec/VariableName
        let(:body) { valid_body.merge(quantity: 0, total_amount: '0.00') }

        run_test! do
          expect(response.parsed_body['errors']['quantity']).to include('must be greater than 0')
        end
      end
    end
  end

  context 'when the same idempotency key is used twice' do
    let(:idempotency_key) { SecureRandom.uuid }
    let(:headers)         { { 'Idempotency-Key' => idempotency_key, 'Content-Type' => 'application/json' } }

    it 'returns the same order on duplicate requests' do
      post '/api/v1/orders', params: valid_body.to_json, headers: headers
      first_response = response.parsed_body

      post '/api/v1/orders', params: valid_body.to_json, headers: headers
      second_response = response.parsed_body

      expect(second_response['id']).to eq(first_response['id'])
      expect(Order.count).to eq(1)
    end
  end
end
