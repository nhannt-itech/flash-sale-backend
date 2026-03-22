# app/operations/concerns/operation_handler.rb
module OperationHandler
  extend ActiveSupport::Concern

  Result = Struct.new(:success?, :failure?, :data, :errors, keyword_init: true)

  included do
    attr_reader :context, :errors

    def initialize(context = {})
      @context = ActiveSupport::HashWithIndifferentAccess.new(context)
      @errors = ActiveModel::Errors.new(self)
    end
  end

  class_methods do
    def call(context = {})
      new(context).execute
    end

    def steps
      @steps ||= []
    end

    def step(method_name, options = {})
      steps << { method: method_name, options: options }
    end
  end

  def execute
    self.class.steps.each do |s|
      send(s[:method])
      return failure_result if errors.any?
    end
    success_result
  end

  private

  def success_result
    Result.new(success?: true, failure?: false, data: context, errors: nil)
  end

  def failure_result
    Result.new(success?: false, failure?: true, data: context, errors: errors.full_messages)
  end
end
