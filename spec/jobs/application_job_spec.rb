# frozen_string_literal: true

describe ApplicationJob do
  let(:test_job_class) do
    Class.new(described_class) do
      def perform(*_args); end
    end
  end

  describe 'inheritance and defaults' do
    it 'inherits from ActiveJob::Base' do
      expect(described_class.superclass).to eq(ActiveJob::Base)
    end

    it 'uses the default queue' do
      expect(test_job_class.new.queue_name).to eq('default')
    end
  end

  describe 'error handling' do
    it 'responds to standard ActiveJob error configurations' do
      expect(described_class).to respond_to(:retry_on)
      expect(described_class).to respond_to(:discard_on)
    end
  end
end
