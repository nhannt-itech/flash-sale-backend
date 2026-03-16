class Order < ApplicationRecord
  belongs_to :product

  enum :status, { pending: 0, completed: 1, failed: 2 }

  validates :customer_name, presence: true
end
