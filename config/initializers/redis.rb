module RedisGate
  REDIS_URL = ENV.fetch("REDIS_URL", "redis://localhost:6379/0")

  REDIS_CONFIG = RedisClient.config(
    url:             REDIS_URL,
    connect_timeout: 1,
    read_timeout:    0.5,
    write_timeout:   0.5
  )

  CLIENT_POOL = REDIS_CONFIG.new_pool(size: ENV.fetch("RAILS_MAX_THREADS", 5).to_i)

  class << self
    def call(*args)
      CLIENT_POOL.call(*args)
    rescue RedisClient::Error => e
      Rails.logger.error("[RedisGate] Command failed: #{args.inspect} - #{e.message}")
      raise
    end

    def get(key)          = call("GET", key)
    def del(key)          = call("DEL", key)
    def exists?(key)      = call("EXISTS", key) == 1
    def pipelined(&block) = CLIENT_POOL.pipelined(&block)

    def set(key, value, expires_in: nil, if_not_exists: false, if_exists: false)
      args = [ "SET", key, value ]
      args << "EX" << expires_in.to_i if expires_in
      args << "NX" if if_not_exists
      args << "XX" if if_exists
      call(*args)
    end

    def set_if_not_exists(key, value, expires_in: nil) = set(key, value, expires_in: expires_in, if_not_exists: true)
    def set_if_exists(key, value, expires_in: nil)     = set(key, value, expires_in: expires_in, if_exists: true)

    def eval(script, keys: [], args: [])
      CLIENT_POOL.call("EVAL", script, keys.size, *keys, *args)
    end

    def lock_manager
      @lock_manager ||= Redlock::Client.new([ REDIS_URL ])
    end
  end
end

KV = RedisGate
