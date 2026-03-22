require 'rails_helper'

RSpec.describe Order, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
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
