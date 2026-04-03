# frozen_string_literal: true

describe Stocks::ReserveService do
  subject(:service) { described_class.new(product, quantity) }

  let(:product)  { create(:product) }
  let(:quantity) { 3 }

  describe '.call' do
    subject(:result) { described_class.call(product, quantity) }

    context 'when stock is sufficient' do
      before { create(:stock, storable: product, quantity: 10) }

      it 'decrements stock by the requested quantity' do
        expect { result }.to change { product.stock.reload.quantity }.from(10).to(7)
      end
    end

    context 'when stock is exactly equal to quantity' do
      before { create(:stock, storable: product, quantity: 3) }

      it 'decrements stock to zero' do
        expect { result }.to change { product.stock.reload.quantity }.from(3).to(0)
      end
    end

    context 'when stock is zero' do
      before { create(:stock, storable: product, quantity: 0) }

      it 'raises InsufficientStockError' do
        expect { result }.to raise_error(Stocks::ReserveService::InsufficientStockError)
      end

      it 'does not modify the stock quantity' do
        expect do
          result
        rescue
          nil
        end.not_to(change { product.stock.reload.quantity })
      end
    end
  end
end
