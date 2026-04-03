# frozen_string_literal: true

describe Api::V1::Orders::CreateContract do
  subject(:contract) { described_class.new }

  let(:valid_params) do
    {
      product_id:   1,
      quantity:     2,
      email:        'user@example.com',
      unit_price:   BigDecimal('10.00'),
      total_amount: BigDecimal('20.00'),
    }
  end

  describe 'with valid params' do
    it 'passes validation' do
      result = contract.call(valid_params)
      expect(result).to be_success
    end
  end

  describe 'product_id' do
    it 'fails when missing' do
      result = contract.call(valid_params.except(:product_id))
      expect(result.errors[:product_id]).to include('is missing')
    end

    it 'fails when not an integer' do
      result = contract.call(valid_params.merge(product_id: 'abc'))
      expect(result.errors[:product_id]).to include('must be an integer')
    end

    it 'fails when nil' do
      result = contract.call(valid_params.merge(product_id: nil))
      expect(result.errors[:product_id]).to include('must be filled')
    end
  end

  describe 'quantity' do
    it 'fails when missing' do
      result = contract.call(valid_params.except(:quantity))
      expect(result.errors[:quantity]).to include('is missing')
    end

    it 'fails when zero' do
      result = contract.call(valid_params.merge(quantity: 0, total_amount: BigDecimal('0')))
      expect(result.errors[:quantity]).to include('must be greater than 0')
    end

    it 'fails when negative' do
      result = contract.call(valid_params.merge(quantity: -1))
      expect(result.errors[:quantity]).to include('must be greater than 0')
    end

    it 'fails when not an integer' do
      result = contract.call(valid_params.merge(quantity: 'two'))
      expect(result.errors[:quantity]).to include('must be an integer')
    end

    it 'fails when quantity exceeds 5' do
      result = contract.call(valid_params.merge(quantity: 6, total_amount: BigDecimal('60.00')))
      expect(result.errors[:quantity]).to include('cannot exceed 5 items per order')
    end

    it 'passes when quantity is exactly 5' do
      result = contract.call(valid_params.merge(quantity: 5, total_amount: BigDecimal('50.00')))
      expect(result).to be_success
    end

    it 'passes when quantity is 1' do
      result = contract.call(valid_params.merge(quantity: 1, total_amount: BigDecimal('10.00')))
      expect(result).to be_success
    end
  end

  describe 'email' do
    it 'fails when missing' do
      result = contract.call(valid_params.except(:email))
      expect(result.errors[:email]).to include('is missing')
    end

    it 'fails when blank' do
      result = contract.call(valid_params.merge(email: ''))
      expect(result.errors[:email]).to include('must be filled')
    end

    it 'fails when nil' do
      result = contract.call(valid_params.merge(email: nil))
      expect(result.errors[:email]).to include('must be filled')
    end
  end

  describe 'unit_price' do
    it 'fails when missing' do
      result = contract.call(valid_params.except(:unit_price))
      expect(result.errors[:unit_price]).to include('is missing')
    end

    it 'fails when zero' do
      result = contract.call(valid_params.merge(unit_price: BigDecimal('0'), total_amount: BigDecimal('0')))
      expect(result.errors[:unit_price]).to include('must be greater than 0')
    end

    it 'fails when negative' do
      result = contract.call(valid_params.merge(unit_price: BigDecimal('-5.00')))
      expect(result.errors[:unit_price]).to include('must be greater than 0')
    end

    it 'fails when nil' do
      result = contract.call(valid_params.merge(unit_price: nil))
      expect(result.errors[:unit_price]).to include('must be filled')
    end
  end

  describe 'total_amount' do
    it 'fails when missing' do
      result = contract.call(valid_params.except(:total_amount))
      expect(result.errors[:total_amount]).to include('is missing')
    end

    it 'fails when zero' do
      result = contract.call(valid_params.merge(total_amount: BigDecimal('0')))
      expect(result.errors[:total_amount]).to include('must be greater than 0')
    end

    it 'fails when negative' do
      result = contract.call(valid_params.merge(total_amount: BigDecimal('-20.00')))
      expect(result.errors[:total_amount]).to include('must be greater than 0')
    end

    it 'fails when nil' do
      result = contract.call(valid_params.merge(total_amount: nil))
      expect(result.errors[:total_amount]).to include('must be filled')
    end
  end

  describe 'total_amount cross-field rule' do
    it 'fails when total_amount does not equal unit_price * quantity' do
      result = contract.call(valid_params.merge(total_amount: BigDecimal('99.00')))
      expect(result.errors[:total_amount]).to include('total_amount must equal unit_price * quantity')
    end

    it 'passes when total_amount exactly equals unit_price * quantity' do
      result = contract.call(valid_params.merge(
                               unit_price:   BigDecimal('15.50'),
                               quantity:     3,
                               total_amount: BigDecimal('46.50'),
                             ))
      expect(result).to be_success
    end

    it 'fails when rounding causes a mismatch' do
      result = contract.call(valid_params.merge(
                               unit_price:   BigDecimal('10.00'),
                               quantity:     2,
                               total_amount: BigDecimal('21.00'),
                             ))
      expect(result.errors[:total_amount]).to include('total_amount must equal unit_price * quantity')
    end
  end

  describe 'multiple errors' do
    it 'returns errors for all invalid fields at once' do
      result = contract.call({})
      expect(result.errors[:product_id]).to be_present
      expect(result.errors[:quantity]).to be_present
      expect(result.errors[:email]).to be_present
      expect(result.errors[:unit_price]).to be_present
      expect(result.errors[:total_amount]).to be_present
    end
  end
end
