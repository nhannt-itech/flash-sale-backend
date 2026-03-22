module RedisGate
  REDIS_CONFIG = RedisClient.config(
    url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"),
    connect_timeout: 1,
    read_timeout: 0.5,
    write_timeout: 0.5
  )

  CLIENT_POOL = REDIS_CONFIG.new_pool(size: ENV.fetch("RAILS_MAX_THREADS", 5).to_i)

  class << self
    def call(*args)
      CLIENT_POOL.call(*args)
    rescue RedisClient::Error => e
      Rails.logger.error("[RedisGate] Command failed: #{args.inspect} - #{e.message}")
      raise e
    end

    def pipelined
      CLIENT_POOL.pipelined { |pipeline| yield pipeline }
    end

    def eval(script, keys: [], args: [])
      CLIENT_POOL.call("EVAL", script, keys.size, *keys, *args)
    end

    def lock_manager
      @lock_manager ||= Redlock::Client.new([ CLIENT_POOL ])
    end

    def lock(key, ttl, options = {}, &block)
      lock_manager.lock!(key, ttl, options, &block)
    end
  end
end

KV = RedisGate
