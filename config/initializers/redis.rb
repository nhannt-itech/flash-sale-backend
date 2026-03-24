if Rails.env.test?
  require "fakeredis"

  REDIS      = Redis.new
  REDIS_LOCK = Redis.new
else
  redis_config = RedisClient.config(host: "localhost", port: 6379, password: nil, db: 0)

  REDIS      = redis_config
  REDIS_LOCK = redis_config.new_pool(timeout: 0.5, size: 5)
end
