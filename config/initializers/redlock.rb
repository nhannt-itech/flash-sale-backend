require "redlock"

if Rails.env.test?
  require "redlock/testing"

  Redlock::Client.testing_mode = :bypass

  RED_LOCK = Redlock::Client.new
else
  require "redis"

  redis_url   = ENV.fetch("REDIS_LOCKED_URL", "redis://localhost:6379/2")
  config       = RedisClient.config(url: redis_url, db: 1)
  redis_store = config.new_pool(timeout: 0.5, size: 5)

  RED_LOCK = Redlock::Client.new([ redis_store ])
end
