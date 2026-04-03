# frozen_string_literal: true

class Stock < ApplicationRecord

  belongs_to :storable, polymorphic: true

end

# == Schema Information
#
# Table name: stocks
#
#  id            :bigint           not null, primary key
#  lock_version  :integer          default(0), not null
#  quantity      :integer          default(0), not null
#  storable_type :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  storable_id   :bigint           not null
#
# Indexes
#
#  index_stocks_on_storable  (storable_type,storable_id) UNIQUE
#
