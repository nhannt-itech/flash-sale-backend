# frozen_string_literal: true

# db/seeds.rb

Rails.logger.debug 'Cleaning database...'
Order.destroy_all
Product.destroy_all

Rails.logger.debug 'Creating products...'

products = [
  { name: 'iPhone 15 Pro', stock: 10, price: 999.99 },
  { name: 'MacBook Pro M3', stock: 5, price: 1999.99 },
  { name: 'AirPods Pro', stock: 50, price: 249.00 },
  { name: 'Flash Sale Item', stock: 1, price: 1.00 },
]

products.each do |product_data|
  Product.create!(product_data)
end

Rails.logger.debug { "Created #{Product.count} products." }
