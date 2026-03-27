class IdempotentService < BaseService
  include ServiceResponder

  PROCESSING_TTL   = 30.seconds
  SUCCESS_TTL      = 24.hours

  def initialize(key, processing_ttl: PROCESSING_TTL, success_ttl: SUCCESS_TTL, &block)
    @cache_key      = "idempotency:#{key}"
    @processing_ttl = processing_ttl
    @success_ttl    = success_ttl
    @block          = block
  end

  def call
    first_time_request? ? perform_and_cache_result : previous_result
  end

  private

  def first_time_request?
    Rails.cache.write(
      @cache_key,
      :processing,
      unless_exist: true,
      expires_in:   @processing_ttl
    )
  end

  def perform_and_cache_result
    result = @block.call

    if result.success?
      Rails.cache.write(@cache_key, result.data, expires_in: @success_ttl)
    else
      Rails.cache.delete(@cache_key)
    end

    result
  rescue StandardError => e
    Rails.cache.delete(@cache_key)

    raise e
  end

  def previous_result
    data = Rails.cache.read(@cache_key)

    if data == :processing
      return failure([ "Your request is being processed. Please wait." ], status: :too_many_requests)
    end

    success(data, status: :ok)
  end
end
