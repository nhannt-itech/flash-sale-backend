class PaymentLog < ApplicationRecord
  belongs_to :payment, optional: true

  def gateway_transaction_id
    payload.dig("vnp_TransactionNo") || payload.dig("momo_transId")
  end
end

# == Schema Information
#
# Table name: payment_logs
#
#  id         :bigint           not null, primary key
#  event_type :string           not null
#  payload    :jsonb            not null
#  created_at :datetime         not null
#  payment_id :bigint
#  request_id :string
#
# Indexes
#
#  index_payment_logs_on_created_at  (created_at)
#  index_payment_logs_on_event_type  (event_type)
#  index_payment_logs_on_payment_id  (payment_id)
#
# Foreign Keys
#
#  fk_rails_...  (payment_id => payments.id)
#
