# frozen_string_literal: true

module Idempotentable

  def validate_idempotency_key!
    return if idempotency_key.present?

    render json: { errors: ['Idempotency-Key header is required'] }, status: :bad_request
  end

  def with_idempotency(prefix:, **, &)
    key = [prefix, idempotency_key].compact.join(':')

    IdempotentService.call(key, **, &)
  end

  private

  def idempotency_key
    request.headers['Idempotency-Key']
  end

end
