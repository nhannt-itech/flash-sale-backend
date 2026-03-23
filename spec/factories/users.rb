FactoryBot.define do
  factory :user do
    sequence(:identifier) { |n| "user_#{n}" }
    role { :guest }

    trait :member do
      role { :member }
    end
  end
end
