# frozen_string_literal: true

module ServiceResponder

  extend ActiveSupport::Concern

  private

  def success(data = nil, status: :ok)
    ServiceResult.success(data, status: status)
  end

  def failure(errors, status: :unprocessable_content)
    ServiceResult.failure(errors, status: status)
  end

end
