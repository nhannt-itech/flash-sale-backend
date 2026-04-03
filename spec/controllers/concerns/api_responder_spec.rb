# frozen_string_literal: true

describe ApiResponder, type: :controller do
  controller(ActionController::API) do
    include ApiResponder

    def index
      render_result(service_result, blueprint: params[:blueprint_class]&.constantize)
    end

    private

    def service_result; end
  end

  describe '#render_result' do
    let(:data_struct) do
      Struct.new(:id, :status, :total_amount, :hidden_field).new(100, 'completed', 150_000, 'secret')
    end

    before do
      test_blueprint = Class.new(Blueprinter::Base) do
        identifier :id
        fields :status, :total_amount
      end

      stub_const('TestOrderBlueprint', test_blueprint)
    end

    context 'when result is success' do
      it 'renders detailed success payload' do
        result = ServiceResult.success(data_struct, status: :ok)
        allow(controller).to receive(:service_result).and_return(result)
        get :index, params: { blueprint_class: 'TestOrderBlueprint' }

        json = response.parsed_body

        expect(response).to have_http_status(:ok)
        expect(json).to include(
          'id'           => 100,
          'status'       => 'completed',
          'total_amount' => 150_000,
        )
        expect(json).not_to have_key('hidden_field')
      end

      it 'renders raw hash data when blueprint is missing' do
        raw_data = { 'message' => 'Operation successful', 'code' => 200 }
        result = ServiceResult.success(raw_data, status: :ok)
        allow(controller).to receive(:service_result).and_return(result)

        get :index

        expect(response.parsed_body).to eq(raw_data)
      end
    end

    context 'when result is failure' do
      it 'renders detailed error messages and correct status' do
        errors = ['Insufficient balance', 'Item not found']
        result = ServiceResult.failure(errors, status: :unprocessable_content)
        allow(controller).to receive(:service_result).and_return(result)
        get :index

        json = response.parsed_body

        expect(response).to have_http_status(:unprocessable_content)
        expect(json).to have_key('errors')
        expect(json['errors']).to be_an(Array)
        expect(json['errors']).to include('Insufficient balance', 'Item not found')
      end

      it 'handles single string error by wrapping it in an array' do
        result = ServiceResult.failure('Single error', status: :bad_request)
        allow(controller).to receive(:service_result).and_return(result)
        get :index

        json = response.parsed_body
        expect(response).to have_http_status(:bad_request)
        expect(json['errors']).to eq(['Single error'])
      end
    end
  end
end
