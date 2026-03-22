class DropRedundantTables < ActiveRecord::Migration[8.1]
  def up
    drop_table :products
    drop_table :orders
  end
end
