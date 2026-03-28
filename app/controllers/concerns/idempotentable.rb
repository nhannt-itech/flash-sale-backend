module Idempotentable
  extend ActiveSupport::Concern

  def validate_idempotency_key!
    return if request.headers["Idempotency-Key"].present?

    render json: { errors: [ "Idempotency-Key header is required" ] }, status: :bad_request
  end

  private

  def idempotency_key
    request.headers["Idempotency-Key"]
  end
end
