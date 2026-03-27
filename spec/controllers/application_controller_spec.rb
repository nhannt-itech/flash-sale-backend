describe ApplicationController, type: :controller do
  describe 'Included Modules' do
    it 'includes ApiValidatable' do
      expect(described_class.ancestors).to include(ApiValidatable)
    end

    it 'includes ApiResponder' do
      expect(described_class.ancestors).to include(ApiResponder)
    end

    it 'includes Idempotentable' do
      expect(described_class.ancestors).to include(Idempotentable)
    end
  end

  describe 'Configuration' do
    it 'inherits from ActionController::API' do
      expect(described_class.superclass).to eq(ActionController::API)
    end
  end
end
