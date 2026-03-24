class ApplicationController < ActionController::API
  include ApiValidatable

  rescue_from ApiValidatable::ValidationError, with: :handle_validation_error

  private

  def handle_validation_error(exception)
    render json: { errors: exception.errors }, status: :unprocessable_entity
  end

  protected

  def validate_idempotency_key!
    return if request.headers["X-Idempotency-Key"].present?

    render json: { errors: [ "X-Idempotency-Key header is required" ] }, status: :bad_request
  end

  def render_result(result, blueprint: nil)
    if result.success?
      data = blueprint ? blueprint.render_as_hash(result.data) : result.data

      render json: data, status: result.status || :ok
    else
      render json: { errors: result.errors }, status: result.status || :unprocessable_entity
    end
  end
end
