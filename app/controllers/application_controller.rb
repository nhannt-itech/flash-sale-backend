class ApplicationController < ActionController::API
  include ApiValidatable
  include ApiResponder
  include Idempotentable
end
