# frozen_string_literal: true

class Product < ApplicationRecord

  has_one :stock, as: :storable, dependent: :destroy

end

# == Schema Information
#
# Table name: products
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  price      :decimal(15, 2)   not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
