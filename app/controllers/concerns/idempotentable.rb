module Idempotentable
  extend ActiveSupport::Concern

  def validate_idempotency_key!
    return if idempotency_key.present?

    render json: { errors: [ "X-Idempotency-Key header is required" ] }, status: :bad_request
  end

  def idempotency_key
    request.headers["X-Idempotency-Key"]
  end
end
