# frozen_string_literal: true

describe ApiValidatable, type: :controller do
  controller(ActionController::API) do
    include ApiValidatable

    def create
      data = validate_with!(TestContract)
      render json: { data: data }, status: :ok
    end
  end

  let(:test_contract) do
    Class.new(Dry::Validation::Contract) do
      params do
        required(:name).filled(:string)
        required(:email).filled(:string)
      end
    end
  end

  before do
    stub_const('TestContract', test_contract)
  end

  describe '#validate_with!' do
    context 'when validation succeeds' do
      it 'returns sanitized data' do
        post :create, params: { name: 'Nhan', email: 'nhan@example.com' }

        json = response.parsed_body
        expect(response).to have_http_status(:ok)
        expect(json['data']).to eq({ 'name' => 'Nhan', 'email' => 'nhan@example.com' })
      end

      it 'ignores extra parameters' do
        post :create, params: {
          name:         'Nhan',
          email:        'nhan@example.com',
          random_stuff: 'ignore_me',
        }

        json = response.parsed_body
        expect(json['data']).not_to have_key('random_stuff')
      end

      it 'filters out rails internal parameters' do
        post :create, params: { name: 'Nhan', email: 'nhan@example.com' }

        json = response.parsed_body
        expect(json['data']).not_to have_key('controller')
        expect(json['data']).not_to have_key('action')
      end
    end

    context 'when validation fails' do
      it 'renders error json with unprocessable_content status' do
        post :create, params: { name: '', email: 'nhan@example.com' }

        json = response.parsed_body
        expect(response).to have_http_status(:unprocessable_content)
        expect(json['errors']).to have_key('name')
        expect(json['errors']['name']).to include('must be filled')
      end
    end
  end

  describe ApiValidatable::ValidationError do
    it 'holds the error hash' do
      errors = { email: ['is missing'] }
      exception = described_class.new(errors)

      expect(exception.errors).to eq(errors)
      expect(exception.message).to eq('Validation Failed')
    end
  end
end
