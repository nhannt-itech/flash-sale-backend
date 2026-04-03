# frozen_string_literal: true

# spec/factories/stocks.rb
FactoryBot.define do
  factory :stock do
    quantity { 10 }
    lock_version { 0 }

    association :storable, factory: :product

    trait :empty do
      quantity { 0 }
    end

    trait :low do
      quantity { 1 }
    end

    trait :for_product do
      association :storable, factory: :product
    end
  end
end
