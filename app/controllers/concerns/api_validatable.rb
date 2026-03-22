# app/controllers/concerns/api_validatable.rb
module ApiValidatable
  extend ActiveSupport::Concern

  class ValidationError < StandardError
    attr_reader :errors

    def initialize(errors)
      @errors = errors
      super("Validation Failed")
    end
  end

  private

  def validate_with!(contract_class)
    contract = contract_class.new
    result = contract.call(params.to_unsafe_h)

    if result.failure?
      raise ValidationError.new(result.errors.to_h)
    end

    result.to_h
  end
end
