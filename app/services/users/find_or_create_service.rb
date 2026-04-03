# frozen_string_literal: true

module Users
  class FindOrCreateService < BaseService

    def initialize(identifier)
      @identifier = identifier
    end

    def call
      User.find_or_create_by!(identifier: @identifier)
    rescue ActiveRecord::RecordNotUnique
      User.find_by!(identifier: @identifier)
    end

  end
end
