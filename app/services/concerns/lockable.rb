module Lockable
  class LockAcquisitionError < StandardError; end

  DEFAULT_CONFIG = {
    ttl:         5.seconds,
    retry_count: 10,
    retry_delay: 0.2.second
  }.freeze

  def with_distributed_lock!(_key, **options)
    key   = "distributed_lock:#{_key}"
    token = SecureRandom.uuid
    config = DEFAULT_CONFIG.merge(**options)

    unless acquire_lock?(key, token, config)
      raise LockAcquisitionError
    end

    yield
  ensure
    unlock(key, token)
  end

  private

  def acquire_lock?(key, token, config)
    ttl         = config[:ttl]
    retry_count = config[:retry_count]
    retry_delay = config[:retry_delay]

    (retry_count + 1).times do |i|
      return true if REDIS.set(key, token, nx: true, ex: ttl)

      jitter = rand(0.01..0.05)

      sleep(retry_delay + jitter) if i < retry_count
    end

    false
  end

  UNLOCK_SCRIPT = <<~LUA
    if redis.call("get", KEYS[1]) == ARGV[1] then
      redis.call("del", KEYS[1])
    end
  LUA

  def unlock(key, token)
    REDIS.eval(UNLOCK_SCRIPT, keys: [ key ], argv: [ token ])
  end
end
