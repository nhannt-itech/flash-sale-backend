# frozen_string_literal: true

class ApplicationController < ActionController::API

  include ApiValidatable
  include ApiResponder

end
