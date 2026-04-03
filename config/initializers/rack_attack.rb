# frozen_string_literal: true

module Rack
  class Attack

    cache.store = Rails.cache

    throttle('orders/create/ip', limit: 200, period: 1.minute) do |req|
      req.ip if req.path == '/api/v1/orders' && req.post?
    end

  end
end
