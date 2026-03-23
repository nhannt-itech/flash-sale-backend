module Users
  class GetOrCreateService < BaseService
    def initialize(email)
      @email = email
    end

    def call
      User.find_or_create_by!(identifier: @email)
    end
  end
end
