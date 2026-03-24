FactoryBot.define do
  factory :order do
    association :user
    total_amount { 100.0 }
    status { :pending }
    expires_at { 30.minutes.from_now }

    trait :paid do
      status { :paid }
    end

    trait :cancelled do
      status { :cancelled }
    end

    trait :expired do
      expires_at { 1.minute.ago }
    end

    trait :discarded do
      discarded_at { Time.current }
    end

    trait :with_items do
      transient do
        items_count { 2 }
      end

      after(:create) do |order, evaluator|
        create_list(:order_item, evaluator.items_count, order: order)
        order.update(total_amount: order.order_items.sum('price * quantity'))
      end
    end
  end
end

# == Schema Information
#
# Table name: orders
#
#  id           :bigint           not null, primary key
#  discarded_at :datetime
#  expires_at   :datetime         not null
#  status       :integer          default("pending"), not null
#  total_amount :decimal(15, 2)   default(0.0), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :bigint           not null
#
# Indexes
#
#  index_orders_on_expires_at                  (expires_at)
#  index_orders_on_status                      (status)
#  index_orders_on_status_and_expires_at_kept  (status,expires_at) WHERE (discarded_at IS NULL)
#  index_orders_on_user_id                     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
