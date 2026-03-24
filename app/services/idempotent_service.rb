class IdempotentService < BaseService
  include ServiceResponder

  PROCESSING_TTL   = 30
  SUCCESS_TTL      = 86_400
  PROCESSING_STATE = "processing"

  def initialize(key, processing_ttl: PROCESSING_TTL, success_ttl: SUCCESS_TTL, &block)
    @key = key
    @processing_ttl = processing_ttl
    @success_ttl = success_ttl
    @block = block
  end

  def call
    if Rails.cache.write(@key, PROCESSING_STATE, unless_exist: true, expires_in: @processing_ttl)
      return execute_and_cache
    end

    resolve_existing
  end

  private

  def execute_and_cache
    result = @block.call

    if result.success?
      Rails.cache.write(@key, result.data, expires_in: @success_ttl)
    else
      Rails.cache.delete(@key)
    end

    result
  rescue StandardError => e
    Rails.cache.delete(@key)

    raise e
  end

  def resolve_existing
    data = Rails.cache.read(@key)

    if data.present? && data != PROCESSING_STATE
      return success(data, status: :ok)
    end

    failure([ "Your request is being processed. Please wait." ], status: :too_many_requests)
  end
end
