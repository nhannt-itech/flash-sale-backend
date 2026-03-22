class Payment < ApplicationRecord
  belongs_to :order
  has_many :payment_logs, dependent: :restrict_with_exception

  enum :status, { initiated: 0, success: 1, failed: 2 }, default: :initiated

  scope :successful, -> { where(status: :success) }
end

# == Schema Information
#
# Table name: payments
#
#  id          :bigint           not null, primary key
#  amount      :decimal(15, 2)   not null
#  provider    :string           not null
#  status      :integer          default("initiated"), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  external_id :string
#  order_id    :bigint           not null
#
# Indexes
#
#  index_payments_on_order_id                  (order_id)
#  index_payments_on_provider_and_external_id  (provider,external_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (order_id => orders.id)
#
