describe Lockable do
  let(:test_class) do
    Class.new do
      include Lockable

      def perform_locked_action(key)
        with_distributed_lock(key) { yield }
      end

      def perform_custom_lock(key, ttl:, retry_count:)
        with_distributed_lock(key, ttl:, retry_count:) { yield }
      end
    end
  end

  let(:instance) { test_class.new }
  let(:lock_key) { "test_lock_key" }

  describe "#with_distributed_lock" do
    context "when lock is successfully acquired" do
      it "yields the block and returns the result" do
        allow(RED_LOCK).to receive(:lock).with(
          lock_key,
          anything,
          hash_including(retry_count: 10)
        ).and_yield(true)

        result = instance.perform_locked_action(lock_key) do
          "success_logic"
        end

        expect(result).to eq("success_logic")
      end
    end

    context "when lock acquisition fails" do
      it "raises a LockAcquisitionError" do
        allow(RED_LOCK).to receive(:lock).and_yield(false)

        expect {
          instance.perform_locked_action(lock_key) { "wont_run" }
        }.to raise_error(Lockable::LockAcquisitionError, /Could not acquire lock/)
      end
    end

    context "with custom parameters" do
      it "passes custom ttl and retry settings to the lock manager" do
        custom_ttl   = 10_000
        custom_retry = 5
        allow(RED_LOCK).to receive(:lock).and_yield(true)

        instance.perform_custom_lock(lock_key, ttl: custom_ttl, retry_count: custom_retry) do
          "ok"
        end

        expect(RED_LOCK).to have_received(:lock).with(
          lock_key,
          custom_ttl,
          hash_including(retry_count: custom_retry)
        )
      end
    end
  end
end
