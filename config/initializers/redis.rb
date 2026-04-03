# frozen_string_literal: true

if Rails.env.test?
  require 'fakeredis'

  REDIS = Redis.new
else
  require 'redis'

  url     = ENV.fetch('REDIS_URL', 'redis://localhost:6379/3')
  threads = ENV.fetch('RAILS_MAX_THREADS', 5)

  REDIS = ConnectionPool::Wrapper.new(size: threads, timeout: 5) { Redis.new(url: url) }
end
