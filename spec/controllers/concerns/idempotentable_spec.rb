describe Idempotentable, type: :controller do
  controller(ActionController::API) do
    include Idempotentable

    before_action :validate_idempotency_key!, only: :create

    def create
      render json: { key: idempotency_key }, status: :ok
    end

    def show
      render json: { key: idempotency_key }, status: :ok
    end
  end

  describe '#idempotency_key' do
    it 'returns the value from X-Idempotency-Key header' do
      request.headers['X-Idempotency-Key'] = 'test-key-123'
      get :show, params: { id: 1 }

      expect(JSON.parse(response.body)['key']).to eq('test-key-123')
    end

    it 'returns nil when the header is missing' do
      get :show, params: { id: 1 }

      expect(JSON.parse(response.body)['key']).to be_nil
    end
  end

  describe '#validate_idempotency_key!' do
    context 'when X-Idempotency-Key header is present' do
      it 'allows the request to proceed' do
        request.headers['X-Idempotency-Key'] = 'unique-key'
        post :create

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['key']).to eq('unique-key')
      end
    end

    context 'when X-Idempotency-Key header is missing' do
      it 'halts the request and renders bad_request error' do
        post :create

        json = JSON.parse(response.body)
        expect(response).to have_http_status(:bad_request)
        expect(json['errors']).to include('X-Idempotency-Key header is required')
      end
    end

    context 'when X-Idempotency-Key header is an empty string' do
      it 'renders bad_request error' do
        request.headers['X-Idempotency-Key'] = ''
        post :create

        expect(response).to have_http_status(:bad_request)
      end
    end
  end
end
