FactoryBot.define do
  factory :order do
    product { nil }
    customer_name { "MyString" }
    status { 1 }
  end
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
