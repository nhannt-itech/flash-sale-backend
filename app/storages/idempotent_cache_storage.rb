class IdempotentCacheStorage
  DEFAULT_PREFIX = "idempotency"

  def initialize(prefix: DEFAULT_PREFIX, adapter: Rails.cache)
    @prefix  = prefix
    @adapter = adapter
  end

  def lock(key, ttl, state)
    @adapter.write(full_key(key), state, unless_exist: true, expires_in: ttl)
  end

  def read(key)
    @adapter.read(full_key(key))
  end

  def write(key, data, ttl)
    @adapter.write(full_key(key), data, expires_in: ttl)
  end

  def delete(key)
    @adapter.delete(full_key(key))
  end

  private

  def full_key(key)
    "#{@prefix}:#{key}"
  end
end
