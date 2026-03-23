describe Orders::CreateRecordService do
  subject(:result) { described_class.new(params, user: user).call }

  let(:user)    { create(:user) }
  let(:product) { create(:product) }
  let(:params) do
    {
      product_id:   product.id,
      quantity:     2,
      unit_price:   50.0,
      total_amount: 100.0
    }
  end

  describe '#call' do
    context 'when params are valid' do
      it 'returns a persisted order' do
        expect(result).to be_persisted
      end

      it 'assigns the correct order attributes' do
        expect(result).to have_attributes(
          user:         user,
          total_amount: 100.0,
          status:       'pending'
        )
      end

      it 'sets expires_at 15 minutes from now' do
        freeze_time do
          expect(result.expires_at).to eq(15.minutes.from_now)
        end
      end

      it 'creates exactly one order item' do
        expect(result.order_items.size).to eq(1)
      end

      it 'assigns correct attributes to the order item' do
        expect(result.order_items.first).to have_attributes(
          product_id: product.id,
          quantity:   2,
          unit_price: 50.0
        )
      end

      it 'increments Order count by 1' do
        expect { result }.to change(Order, :count).by(1)
      end

      it 'increments OrderItem count by 1' do
        expect { result }.to change(OrderItem, :count).by(1)
      end
    end

    context 'when total_amount is missing' do
      let(:params) { super().merge(total_amount: nil) }

      it 'raises ActiveRecord::NotNullViolation' do
        expect { result }.to raise_error(ActiveRecord::NotNullViolation)
      end
    end

    context 'when product does not exist' do
      let(:params) { super().merge(product_id: 0) }

      it 'raises ActiveRecord::RecordInvalid' do
        expect { result }.to raise_error(ActiveRecord::RecordInvalid)
      end
    end

    context 'when quantity is missing' do
      let(:params) { super().merge(quantity: nil) }

      it 'raises ActiveRecord::NotNullViolation' do
        expect { result }.to raise_error(ActiveRecord::NotNullViolation)
      end
    end
  end
end
