class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :product, null: false, foreign_key: true
      t.string :customer_name
      t.integer :status

      t.timestamps
    end
  end
end
