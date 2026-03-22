class IdempotentExecutor
  PROCESSING_TTL   = 30
  SUCCESS_TTL      = 86_400
  PROCESSING_STATE = "processing"

  class << self
    def call(key, processing_ttl: PROCESSING_TTL, success_ttl: SUCCESS_TTL)
      if KV.set_if_not_exists(key, PROCESSING_STATE, expires_in: processing_ttl) == "OK"
        return execute_and_cache(key, success_ttl) { yield }
      end

      resolve_existing(key)
    end

    private

    def execute_and_cache(key, success_ttl)
      result = yield

      result.success? ? KV.set(key, result.data.to_json, expires_in: success_ttl) : KV.del(key)

      result
    rescue StandardError => e
      KV.del(key)

      raise e
    end

    def resolve_existing(key)
      existing = KV.get(key)

      if existing && existing != PROCESSING_STATE
        data = JSON.parse(existing, object_class: OpenStruct)

        return ServiceResult.success(data, status: :ok)
      end

      ServiceResult.failure([ "Your request is being processed. Please wait." ], status: :too_many_requests)
    end
  end
end
