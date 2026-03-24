describe ApplicationController, type: :controller do
  controller do
    def test_validation_error
      raise ApiValidatable::ValidationError.new([ "Invalid data" ])
    end

    def test_idempotency
      return if validate_idempotency_key!

      render json: { message: "success" }
    end

    def test_render_success
      result = ServiceResult.success({ id: 1 }, status: :ok)
      render_result(result)
    end

    def test_render_failure
      result = ServiceResult.failure([ "Something went wrong" ], status: :bad_request)
      render_result(result)
    end
  end

  describe "Error Handling" do
    it "handles ApiValidatable::ValidationError with 422" do
      routes.draw { get "test_validation_error" => "anonymous#test_validation_error" }
      get :test_validation_error

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["errors"]).to eq([ "Invalid data" ])
    end
  end

  describe "#validate_idempotency_key!" do
    before do
      routes.draw { get "test_idempotency" => "anonymous#test_idempotency" }
    end

    it "returns 400 if X-Idempotency-Key is missing" do
      get :test_idempotency

      expect(response).to have_http_status(:bad_request)
      expect(JSON.parse(response.body)["errors"]).to include("X-Idempotency-Key header is required")
    end

    it "proceeds if X-Idempotency-Key is present" do
      request.headers["X-Idempotency-Key"] = "unique-key"
      get :test_idempotency
      expect(response).to have_http_status(:ok)
    end
  end

  describe "#render_result" do
    before do
      routes.draw {
        get "test_render_success" => "anonymous#test_render_success"
        get "test_render_failure" => "anonymous#test_render_failure"
      }
    end

    it "renders success data and status" do
      get :test_render_success
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq({ "id" => 1 })
    end

    it "renders error messages and status on failure" do
      get :test_render_failure
      expect(response).to have_http_status(:bad_request)
      expect(JSON.parse(response.body)["errors"]).to eq([ "Something went wrong" ])
    end
  end
end
