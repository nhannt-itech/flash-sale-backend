# frozen_string_literal: true

describe Lockable do
  let(:client)     { Class.new { include Lockable }.new }
  let(:lock_key)   { 'resource_123' }
  let(:redis_mock) { instance_double(Redis) }

  before do
    stub_const('REDIS', redis_mock)
    allow(client).to receive(:sleep)
    allow(redis_mock).to receive(:eval)
  end

  describe '#with_distributed_lock!' do
    context 'when the lock is acquired on the first try' do
      it 'executes the block and unlocks afterwards' do
        allow(redis_mock).to receive(:set).with(
          "distributed_lock:#{lock_key}", kind_of(String), nx: true, ex: 5.seconds
        ).and_return(true)

        expect { |b| client.with_distributed_lock!(lock_key, &b) }.to yield_control

        expect(redis_mock).to have_received(:eval).once
      end
    end

    context 'when the lock is busy but acquired after retries' do
      it 'retries and eventually executes the block' do
        allow(redis_mock).to receive(:set).exactly(3).times.and_return(false, false, true)

        expect { |b| client.with_distributed_lock!(lock_key, &b) }.to yield_control

        expect(redis_mock).to have_received(:eval).once
      end

      it 'waits for the retry_delay between attempts' do
        allow(redis_mock).to receive(:set).twice.and_return(false, true)

        client.with_distributed_lock!(lock_key) { 'done' }

        expect(client).to have_received(:sleep).with(instance_of(Float))
      end
    end

    context 'when the lock cannot be acquired within retry limits' do
      it 'raises a LockAcquisitionError' do
        allow(redis_mock).to receive(:set).exactly(11).times.and_return(false)

        expect do |b|
          client.with_distributed_lock!(lock_key, &b)
        end.to raise_error(Lockable::LockAcquisitionError)
      end
    end

    context 'when an exception occurs inside the block' do
      it 'still ensures the lock is released' do
        allow(redis_mock).to receive(:set).and_return(true)

        expect do
          client.with_distributed_lock!(lock_key) { raise 'Business Logic Error' }
        end.to raise_error('Business Logic Error')

        expect(redis_mock).to have_received(:eval).once
      end
    end

    context 'with custom configuration' do
      it 'uses the provided TTL instead of the default' do
        custom_ttl = 10.seconds

        allow(redis_mock).to receive(:set)
          .with("distributed_lock:#{lock_key}", kind_of(String), nx: true, ex: custom_ttl)
          .and_return(true)

        expect { |b| client.with_distributed_lock!(lock_key, ttl: custom_ttl, &b) }.to yield_control
      end

      it 'uses the provided retry_count' do
        custom_retry = 5
        allow(redis_mock).to receive(:set).exactly(custom_retry + 1).times.and_return(false)

        expect do
          client.with_distributed_lock!(lock_key, retry_count: custom_retry) { 'logic' }
        end.to raise_error(Lockable::LockAcquisitionError)
      end

      it 'uses the provided retry_delay for sleeping' do
        custom_delay = 1.second
        allow(redis_mock).to receive(:set).and_return(false, true)

        client.with_distributed_lock!(lock_key, retry_delay: custom_delay) { 'logic' }

        expect(client).to have_received(:sleep).with(be >= custom_delay.to_f)
      end
    end
  end

  describe 'Private #unlock' do
    it 'calls redis eval with the correct Lua script and token' do
      token = 'uuid-123'

      client.send(:unlock, lock_key, token)

      expect(redis_mock).to have_received(:eval).with(
        /if redis\.call\("get", KEYS\[1\]\) == ARGV\[1\]/,
        keys: [lock_key],
        argv: [token],
      ).once
    end
  end
end
