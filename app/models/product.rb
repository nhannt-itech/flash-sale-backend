class Product < ApplicationRecord
  has_many :orders

  validates :name, presence: true
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :price, numericality: { greater_than: 0 }
end

# == Schema Information
#
# Table name: products
#
#  id         :integer          not null, primary key
#  created_at :datetime         not null
#  name       :string
#  price      :decimal(, )
#  stock      :integer
#  updated_at :datetime         not null
#
