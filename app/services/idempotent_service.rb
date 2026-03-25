class IdempotentService < BaseService
  include ServiceResponder

  PROCESSING_TTL   = 30
  SUCCESS_TTL      = 86_400
  PROCESSING_STATE = "processing"

  def initialize(key, **options, &block)
    @key            = key
    @storage        = IdempotentCacheStorage.new
    @processing_ttl = options.fetch(:processing_ttl, PROCESSING_TTL)
    @success_ttl    = options.fetch(:success_ttl, SUCCESS_TTL)
    @block          = block
  end

  def call
    return execute_with_safety if acquire_lock

    resolve_existing
  end

  private

  def acquire_lock
    @storage.lock(@key, @processing_ttl, PROCESSING_STATE)
  end

  def execute_with_safety
    result = @block.call

    if result.success?
      @storage.write(@key, result.data,  @success_ttl)
    else
      @storage.delete(@key)
    end

    result
  rescue StandardError => e
    @storage.delete(@key)

    raise e
  end

  def resolve_existing
    data = @storage.read(@key)

    if data.present? && data != PROCESSING_STATE
      return success(data, status: :ok)
    end

    failure([ "Your request is being processed. Please wait." ], status: :too_many_requests)
  end
end
