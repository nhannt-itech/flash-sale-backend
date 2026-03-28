class IdempotentService < BaseService
  include ServiceResponder

  PROCESSING     = "processing"
  PROCESSING_TTL = 30.seconds
  SUCCESS_TTL    = 24.hours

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
    REDIS.set(@cache_key, PROCESSING, nx: true, ex: @processing_ttl)
  end

  def perform_and_cache_result
    result = @block.call

    if result.success?
      REDIS.set(@cache_key, Marshal.dump(result), ex: @success_ttl)
    else
      REDIS.del(@cache_key)
    end

    result
  rescue StandardError => e
    REDIS.del(@cache_key)

    raise e
  end

  def previous_result
    result = REDIS.get(@cache_key)

    if result == PROCESSING
      return failure([ "Your request is being processed. Please wait." ], status: :too_many_requests)
    end

    Marshal.load(result)
  end
end
