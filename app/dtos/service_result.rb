# frozen_string_literal: true

class ServiceResult

  attr_reader :data, :errors, :status

  def initialize(success:, status:, data: nil, errors: [])
    @success  = success
    @data     = data
    @errors   = Array(errors)
    @status = status
  end

  def success? = @success
  def failure? = !@success

  class << self

    def success(data = nil, status:)
      new(success: true, data: data, status: status)
    end

    def failure(errors, status:)
      new(success: false, errors: errors, status: status)
    end

  end

end
