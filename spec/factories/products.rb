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
#  id         :bigint           not null, primary key
#  name       :string           not null
#  price      :decimal(15, 2)   not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
