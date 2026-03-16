FactoryBot.define do
  factory :order do
    product { nil }
    customer_name { "MyString" }
    status { 1 }
  end
end
