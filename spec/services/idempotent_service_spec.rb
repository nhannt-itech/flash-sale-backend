describe IdempotentService do
  subject(:service) do
    described_class.new(cache_key, processing_ttl: processing_ttl, success_ttl: success_ttl) do
      block_spy[:executed] = true
      block_spy[:behavior].call
    end
  end

  let(:cache_key)      { "test_idempotency_key" }
  let(:success_data)   { { order_id: 123 } }
  let(:processing_ttl) { 30 }
  let(:success_ttl)    { 86_400 }

  let(:success_result) { ServiceResult.success(success_data, status: :created) }
  let(:failure_result) { ServiceResult.failure([ "API Error" ], status: :unprocessable_entity) }

  let(:block_spy) { { executed: false, behavior: -> { success_result } } }

  before { Rails.cache.clear }

  describe "#call" do
    context "when the key does not exist (First Call)" do
      it "executes the block and caches the result" do
        result = service.call

        expect(block_spy[:executed]).to be true
        expect(result.success?).to be true
        expect(result.data).to eq(success_data)
        expect(Rails.cache.read("idempotency:#{cache_key}")).to eq(success_data)
      end

      it "sets the correct TTLs for both processing and success states" do
        allow(Rails.cache).to receive(:write).and_call_original
        full_key = "idempotency:#{cache_key}"

        service.call

        expect(Rails.cache).to have_received(:write).with(
          full_key,
          "processing",
          hash_including(expires_in: processing_ttl)
        ).ordered
        expect(Rails.cache).to have_received(:write).with(
          full_key,
          success_data,
          hash_including(expires_in: success_ttl)
        ).ordered
      end

      context "when the block returns a failure" do
        before { block_spy[:behavior] = -> { failure_result } }

        it "deletes the processing key and returns the failure result" do
          result = service.call

          expect(result.failure?).to be true
          expect(Rails.cache.exist?(cache_key)).to be false
        end
      end

      context "when the block raises an exception" do
        before { block_spy[:behavior] = -> { raise StandardError, "Boom" } }

        it "cleans up the cache and re-raises the error" do
          expect { service.call }.to raise_error(StandardError, "Boom")
          expect(Rails.cache.exist?(cache_key)).to be false
        end
      end
    end

    context "when the key is in 'processing' state (Concurrent Call)" do
      before { Rails.cache.write("idempotency:#{cache_key}", "processing", expires_in: processing_ttl) }

      it "returns a too_many_requests failure without executing the block" do
        result = service.call

        expect(block_spy[:executed]).to be false
        expect(result.status).to eq(:too_many_requests)
        expect(result.errors.first).to match(/being processed/)
      end
    end

    context "when the key already contains success data (Subsequent Call)" do
      before { Rails.cache.write("idempotency:#{cache_key}", success_data, expires_in: success_ttl) }

      it "returns the cached data directly" do
        result = service.call

        expect(block_spy[:executed]).to be false
        expect(result.success?).to be true
        expect(result.data).to eq(success_data)
        expect(result.status).to eq(:ok)
      end
    end
  end
end
