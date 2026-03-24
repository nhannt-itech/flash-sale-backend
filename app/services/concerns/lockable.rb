module Lockable
  extend ActiveSupport::Concern

  class LockAcquisitionError < StandardError; end

  LOCK_TTL         = 5_000
  LOCK_RETRY_COUNT = 10
  LOCK_RETRY_DELAY = 200

  private

  def with_distributed_lock(
    lock_key,
    ttl:         LOCK_TTL,
    retry_count: LOCK_RETRY_COUNT,
    retry_delay: LOCK_RETRY_DELAY
  )
    RED_LOCK.lock(lock_key, ttl, retry_count: retry_count, retry_delay: retry_delay) do |acquired|
      raise LockAcquisitionError, "Could not acquire lock for #{lock_key}" unless acquired

      return yield
    end
  end
end
