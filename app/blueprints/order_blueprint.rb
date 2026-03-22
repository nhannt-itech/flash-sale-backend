class OrderBlueprint < Blueprinter::Base
  identifier :id

  fields :status, :total_amount
end
