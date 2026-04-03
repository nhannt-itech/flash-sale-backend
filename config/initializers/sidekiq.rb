# frozen_string_literal: true

sidekiq_redis = { url: ENV.fetch('REDIS_SIDEKIQ_URL', 'redis://localhost:6379/1') }

Sidekiq.configure_server do |config|
  config.redis = sidekiq_redis
end

Sidekiq.configure_client do |config|
  config.redis = sidekiq_redis
end

Sidekiq.logger.level = Logger::WARN if Rails.env.test?
