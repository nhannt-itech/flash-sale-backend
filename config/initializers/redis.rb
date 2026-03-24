require "redlock"

if Rails.env.test?
  require "fakeredis"

  REDIS      = Redis.new
  REDIS_LOCK = Redis.new
  RED_LOCK   = Redlock::Client.new([ REDIS_LOCK ])
else
  require "redis"

  redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/1")
  config     = RedisClient.config(url: redis_url, db: 1)

  REDIS      = config
  REDIS_LOCK = config.new_pool(timeout: 0.5, size: 5)
  RED_LOCK   = Redlock::Client.new([ REDIS_LOCK ])
end
