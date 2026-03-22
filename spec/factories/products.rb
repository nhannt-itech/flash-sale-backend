FactoryBot.define do
  factory :product do
    name { "MyString" }
    stock { 1 }
    price { "9.99" }
  end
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
