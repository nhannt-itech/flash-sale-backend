# frozen_string_literal: true

describe Orders::CancelExpiredJob, type: :job do
  subject(:perform) { described_class.new.perform(order_id) }

  let(:stock)      { create(:stock, quantity: 5) }
  let(:product)    { create(:product, stock: stock) }
  let(:order)      { create(:order, :expired, status: :pending) }
  let(:order_item) { create(:order_item, product: product, order: order, quantity: 2) }
  let(:order_id)   { order.id }

  describe 'sidekiq options' do
    it 'enqueues on the critical queue' do
      expect(described_class.sidekiq_options['queue']).to eq('critical')
    end

    it 'retries 5 times' do
      expect(described_class.sidekiq_options['retry']).to eq(5)
    end
  end

  describe 'retry backoff' do
    let(:retry_block) { described_class.sidekiq_retry_in_block }

    context 'when exception is StaleObjectError' do
      it 'backs off linearly by count' do
        exception = ActiveRecord::StaleObjectError.new

        expect(retry_block.call(2, exception)).to eq(15)
      end
    end

    context 'when exception is any other error' do
      it 'uses the default sidekiq backoff' do
        exception = StandardError.new

        expect(retry_block.call(0, exception)).to eq(:default)
      end
    end
  end

  describe '#perform' do
    context 'when order does not exist' do
      let(:order_id) { -1 }

      it 'returns early without raising' do
        expect { perform }.not_to raise_error
      end
    end

    context 'when order is not expired' do
      let(:order) { create(:order, status: :paid) }

      it 'returns early without cancelling' do
        perform

        expect(order.reload.status).to eq('paid')
      end
    end

    context 'when order is expired' do
      before do
        order_item.product.reload
      end

      it 'cancels the order' do
        perform

        expect(order.reload.status).to eq('cancelled')
      end

      it 'restores the reserved stock quantity' do
        expect { perform }.to change { stock.reload.quantity }.from(5).to(7)
      end

      it 'cancels order and restores stock atomically' do
        allow_any_instance_of(Stock).to receive(:increment!).and_raise(ActiveRecord::StatementInvalid) # rubocop:disable RSpec/AnyInstance

        expect { perform }.to raise_error(ActiveRecord::StatementInvalid)
        expect(order.reload.status).to eq('pending')
      end
    end
  end
end
