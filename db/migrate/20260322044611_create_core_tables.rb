class CreateCoreTables < ActiveRecord::Migration[8.1]
  def change
    create_products_table
    create_stock_table
    create_users_table
    create_orders_table
    create_order_items_table
    create_payments_table
    create_payment_logs_table
  end

  private

  def create_products_table
    create_table :products do |t|
      t.string  :name,   null: false
      t.decimal :price,  null: false, precision: 15, scale: 2

      t.timestamps
    end
  end

  def create_stock_table
    create_table :stocks do |t|
      t.references :storable, polymorphic: true, null: false, index: { unique: true }

      t.integer :quantity, default: 0, null: false
      t.integer :lock_version, default: 0, null: false

      t.timestamps
    end
  end

  def create_orders_table
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true

      t.decimal    :total_amount, null: false, precision: 15, scale: 2, default: 0
      t.integer    :status, null: false, default: 0
      t.datetime   :expires_at, null: false
      t.datetime   :discarded_at
      t.timestamps
    end

    add_index :orders, :status
    add_index :orders, :expires_at
    add_index :orders, [ :status, :expires_at ], where: "discarded_at IS NULL", name: "index_orders_on_status_and_expires_at_kept"
  end

  def create_users_table
    create_table :users do |t|
      t.string :identifier, null: false
      t.integer :role, default: 0, null: false

      t.timestamps
    end

    add_index :users, :identifier, unique: true
  end

  def create_order_items_table
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true

      t.integer :quantity, null: false, default: 1
      t.decimal :unit_price, precision: 15, scale: 2, null: false

      t.timestamps
    end

    add_check_constraint :stocks, "quantity >= 0", name: "stocks_quantity_non_negative"
  end

  def create_payments_table
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true

      t.string :external_id
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.integer :status, default: 0, null: false
      t.string :provider, null: false

      t.timestamps
    end

    add_index :payments, [ :provider, :external_id ], unique: true
  end

  def create_payment_logs_table
    create_table :payment_logs do |t|
      t.references :payment, foreign_key: true, index: true

      t.string :event_type, null: false
      t.jsonb :payload, null: false, default: {}
      t.string :request_id

      t.datetime :created_at, null: false
    end

    add_index :payment_logs, :event_type
    add_index :payment_logs, :created_at
  end
end
