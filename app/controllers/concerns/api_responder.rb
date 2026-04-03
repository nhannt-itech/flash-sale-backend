# frozen_string_literal: true

module ApiResponder

  extend ActiveSupport::Concern

  def render_result(result, blueprint: nil)
    data = if result.success?
             blueprint&.render_as_hash(result.data) || result.data
           else
             { errors: result.errors }
           end

    render json: data, status: result.status
  end

end
