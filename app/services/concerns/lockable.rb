# frozen_string_literal: true

module Lockable

  class LockAcquisitionError < StandardError; end

  UNLOCK_SCRIPT = <<~LUA
    if redis.call("get", KEYS[1]) == ARGV[1] then
      redis.call("del", KEYS[1])
    end
  LUA

  DEFAULT_CONFIG = {
    ttl:         5.seconds,
    retry_count: 10,
    retry_delay: 0.2.seconds,
  }.freeze

  def with_distributed_lock!(origin_key, **)
    key   = "distributed_lock:#{origin_key}"
    token = SecureRandom.uuid
    config = DEFAULT_CONFIG.merge(**)

    raise LockAcquisitionError unless acquire_lock?(key, token, config)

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

      jitter = rand(0.01..0.05).seconds

      sleep(retry_delay + jitter) if i < retry_count
    end

    false
  end

  def unlock(key, token)
    REDIS.eval(UNLOCK_SCRIPT, keys: [key], argv: [token])
  end

end
