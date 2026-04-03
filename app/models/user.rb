# frozen_string_literal: true

class User < ApplicationRecord

  has_many :orders, dependent: :restrict_with_exception
  has_many :payments, through: :orders

  enum :role, { guest: 0, member: 1 }, default: :guest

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
