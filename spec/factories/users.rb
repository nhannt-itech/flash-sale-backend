# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:identifier) { |n| "user_#{n}" }
    role { :guest }

    trait :member do
      role { :member }
    end
  end
end

# == Schema Information
#
# Table name: users
#
#  id         :bigint           not null, primary key
#  identifier :string           not null
#  role       :integer          default("guest"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_users_on_identifier  (identifier) UNIQUE
#
