# frozen_string_literal: true

describe IdempotentService do
  subject(:service) do
    described_class.new(cache_key, processing_ttl: processing_ttl, success_ttl: success_ttl) do
      block_spy[:executed] = true
      block_spy[:behavior].call
    end
  end

  let(:cache_key)      { 'test_key' }
  let(:full_key)       { "idempotency:#{cache_key}" }
  let(:processing_ttl) { 30.seconds }
  let(:success_ttl)    { 24.hours }

  let(:success_result) { ServiceResult.success({ order_id: 123 }, status: :created) }
  let(:failure_result) { ServiceResult.failure(['API Error'], status: :unprocessable_content) }
  let(:block_spy)      { { executed: false, behavior: -> { success_result } } }

  before { Rails.cache.clear }

  describe '#call' do
    context 'when the key does not exist (First Call)' do
      it 'executes the block and caches the service result' do
        result        = service.call
        cached_result = Rails.cache.read(full_key)

        expect(block_spy[:executed]).to be true
        [result, cached_result].each do |r|
          expect(r.success?).to be true
          expect(r.status).to eq(:created)
          expect(r.data).to eq(success_result.data)
        end
      end

      it 'sets the correct options for Rails.cache' do
        allow(Rails.cache).to receive(:write).and_call_original

        service.call

        expect(Rails.cache).to have_received(:write).with(
          full_key, 'processing', expires_in: processing_ttl, unless_exist: true
        ).ordered
        expect(Rails.cache).to have_received(:write).with(
          full_key, success_result, expires_in: success_ttl
        ).ordered
      end

      context 'when the block returns a failure' do
        before { block_spy[:behavior] = -> { failure_result } }

        it 'deletes the processing key and returns the failure result' do
          result = service.call

          expect(result.failure?).to be true
          expect(Rails.cache.exist?(full_key)).to be false
        end
      end

      context 'when the block raises an exception' do
        before { block_spy[:behavior] = -> { raise StandardError, 'Boom' } }

        it 'cleans up the cache and re-raises the error' do
          expect { service.call }.to raise_error(StandardError, 'Boom')
          expect(Rails.cache.exist?(full_key)).to be false
        end
      end
    end

    context "when the key is in 'processing' state (Concurrent Call)" do
      before { Rails.cache.write(full_key, 'processing', expires_in: processing_ttl) }

      it 'returns a conflict failure without executing the block' do
        result = service.call

        expect(block_spy[:executed]).to be false
        expect(result.status).to eq(:conflict)
        expect(result.errors.first).to match(/being processed/)
      end
    end

    context 'when the key already contains success data (Subsequent Call)' do
      before { Rails.cache.write(full_key, success_result, expires_in: success_ttl) }

      it 'returns the cached result object directly' do
        result = service.call

        expect(block_spy[:executed]).to be false
        expect(result.success?).to be true
        expect(result.data).to eq(success_result.data)
        expect(result.status).to eq(:created)
      end
    end
  end
end
