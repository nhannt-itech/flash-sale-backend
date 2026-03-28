describe IdempotentService do
  subject(:service) do
    described_class.new(cache_key, processing_ttl: processing_ttl, success_ttl: success_ttl) do
      block_spy[:executed] = true
      block_spy[:behavior].call
    end
  end

  let(:cache_key)      { "test_key" }
  let(:full_key)       { "idempotency:#{cache_key}" }
  let(:success_data)   { { order_id: 123 } }
  let(:processing_ttl) { 30.seconds }
  let(:success_ttl)    { 24.hours }

  let(:success_result) { ServiceResult.success(success_data, status: :created) }
  let(:failure_result) { ServiceResult.failure([ "API Error" ], status: :unprocessable_content) }

  let(:block_spy) { { executed: false, behavior: -> { success_result } } }

  before { REDIS.flushdb }

  describe "#call" do
    context "when the key does not exist (First Call)" do
      it "executes the block and caches the service result" do
        result = service.call

        expect(block_spy[:executed]).to be true
        expect(result).to eq(success_result)
        expect(REDIS.get(full_key)).to eq(Marshal.dump(success_result))
      end

      it "sets the correct TTLs and options in order" do
        allow(REDIS).to receive(:set).and_call_original

        service.call

        expect(REDIS).to have_received(:set).with(
          full_key, "processing", hash_including(nx: true, ex: processing_ttl)
        ).ordered
        expect(REDIS).to have_received(:set).with(
          full_key, Marshal.dump(success_result), hash_including(ex: success_ttl)
        ).ordered
      end

      context "when the block returns a failure" do
        before { block_spy[:behavior] = -> { failure_result } }

        it "deletes the processing key and returns the failure result" do
          result = service.call

          expect(result.failure?).to be true
          expect(REDIS.exists?(full_key)).to be false
        end
      end

      context "when the block raises an exception" do
        before { block_spy[:behavior] = -> { raise StandardError, "Boom" } }

        it "cleans up the cache and re-raises the error" do
          expect { service.call }.to raise_error(StandardError, "Boom")
          expect(REDIS.exists?(full_key)).to be false
        end
      end
    end

    context "when the key is in 'processing' state (Concurrent Call)" do
      before { REDIS.set(full_key, "processing", nx: true, ex: processing_ttl) }

      it "returns a too_many_requests failure without executing the block" do
        result = service.call

        expect(block_spy[:executed]).to be false
        expect(result.status).to eq(:too_many_requests)
        expect(result.errors.first).to match(/being processed/)
      end
    end

    context "when the key already contains success data (Subsequent Call)" do
      before { REDIS.set(full_key, Marshal.dump(success_result), ex: success_ttl) }

      it "returns the cached result object directly" do
        result = service.call

        expect(block_spy[:executed]).to be false
        expect(result.success?).to be true
        expect(result.data).to eq(success_data)
        expect(result.status).to eq(:created)
      end
    end
  end
end
