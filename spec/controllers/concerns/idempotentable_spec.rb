# frozen_string_literal: true

describe Idempotentable, type: :controller do
  controller(ActionController::API) do
    include Idempotentable

    before_action :validate_idempotency_key!, only: :create

    def create
      with_idempotency(prefix: 'custom-prefix') do
        render json: { key: idempotency_key }, status: :ok
      end
    end
  end

  before do
    allow(IdempotentService).to receive(:call).and_yield
  end

  describe '#idempotency_key' do
    it 'returns the value from Idempotency-Key header' do
      request.headers['Idempotency-Key'] = 'test-key-123'

      post :create

      expect(response.parsed_body['key']).to eq('test-key-123')
    end

    it 'returns nil when the header is missing' do
      post :create

      expect(response.parsed_body['key']).to be_nil
    end
  end

  describe '#validate_idempotency_key!' do
    context 'when Idempotency-Key header is present' do
      it 'allows the request to proceed' do
        request.headers['Idempotency-Key'] = 'unique-key'

        post :create

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body['key']).to eq('unique-key')
      end
    end

    context 'when Idempotency-Key header is missing' do
      it 'halts the request and renders bad_request error' do
        post :create

        json = response.parsed_body

        expect(response).to have_http_status(:bad_request)
        expect(json['errors']).to include('Idempotency-Key header is required')
      end
    end

    context 'when Idempotency-Key header is an empty string' do
      it 'renders bad_request error' do
        request.headers['Idempotency-Key'] = ''

        post :create

        expect(response).to have_http_status(:bad_request)
      end
    end
  end

  describe '#with_idempotency' do
    it 'calls idempotency service' do
      request.headers['Idempotency-Key'] = 'test-key-123'

      post :create

      expect(IdempotentService).to have_received(:call).with('custom-prefix:test-key-123')
    end
  end
end
