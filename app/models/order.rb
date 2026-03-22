class Order < ApplicationRecord
  belongs_to :product

  enum :status, { pending: 0, completed: 1, failed: 2 }

  validates :customer_name, presence: true
end

# == Schema Information
#
# Table name: orders
#
#  id            :integer          not null, primary key
#  created_at    :datetime         not null
#  customer_name :string
#  product_id    :integer          not null
#  status        :integer
#  updated_at    :datetime         not null
#
# Indexes
#
#  index_orders_on_product_id  (product_id)
#
