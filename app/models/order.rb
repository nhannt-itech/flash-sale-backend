class Order < ApplicationRecord
  include Discard::Model

  belongs_to :user

  has_many :order_items, dependent: :restrict_with_exception
  has_many :payments, dependent: :restrict_with_exception
  has_many :products, through: :order_items

  enum :status, {
    pending: 0,
    paid: 1,
    cancelled: 2,
    expired: 3
  }, default: :pending

  scope :to_be_expired, -> { kept.pending.where("expires_at <= ?", Time.current) }

  # def fully_paid?
  #   payments.success.sum(:amount) >= total_amount
  # end

  accepts_nested_attributes_for :order_items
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
