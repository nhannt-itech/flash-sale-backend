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
    if KV.set_if_not_exists(@key, PROCESSING_STATE, expires_in: @processing_ttl) == "OK"
      return execute_and_cache
    end

    resolve_existing
  end

  private

  def execute_and_cache
    result = @block.call

    if result.success?
      KV.set(@key, result.data.to_json, expires_in: @success_ttl)
    else
      KV.del(@key)
    end

    result
  rescue StandardError => e
    KV.del(@key)

    raise e
  end

  def resolve_existing
    existing = KV.get(@key)

    if existing && existing != PROCESSING_STATE
      data = JSON.parse(existing, object_class: OpenStruct)

      return success(data, status: :ok)
    end

    failure([ "Your request is being processed. Please wait." ], status: :too_many_requests)
  end
end
