class Product < ApplicationRecord
  has_many :order_items, dependent: :restrict_with_exception
  has_many :orders, through: :order_items

  has_one :stock, as: :storable, dependent: :destroy
end

# == Schema Information
#
# Table name: products
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  price      :decimal(15, 2)   not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
