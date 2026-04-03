# frozen_string_literal: true

class OrderBlueprint < Blueprinter::Base

  identifier :id

  fields :status, :total_amount

end
