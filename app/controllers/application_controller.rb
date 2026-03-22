class ApplicationController < ActionController::API
  include ApiValidatable

  rescue_from ApiValidatable::ValidationError, with: :handle_validation_error

  private

  def handle_validation_error(exception)
    render json: {
      status: "error",
      code: "VALIDATION_FAILED",
      errors: exception.errors
    }, status: :unprocessable_entity
  end
end
