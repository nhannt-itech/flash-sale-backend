# frozen_string_literal: true

describe Users::FindOrCreateService do
  subject(:result) { described_class.call(identifier) }

  let(:identifier) { 'nhan@example.com' }

  context 'when user already exists' do
    let!(:existing_user) { User.create!(identifier: identifier) }

    it 'returns the existing user' do
      expect do
        expect(result).to eq(existing_user)
      end.not_to change(User, :count)
    end
  end

  context 'when user does not exist' do
    it 'creates and returns a new user' do
      expect do
        expect(result.identifier).to eq(identifier)
      end.to change(User, :count).by(1)
    end
  end

  context 'when a race condition occurs' do
    it 'rescues RecordNotUnique and finds the user' do
      allow(User).to receive(:find_or_create_by!).and_raise(ActiveRecord::RecordNotUnique)
      allow(User).to receive(:find_by!).with(identifier: identifier).and_call_original
      created_by_other_thread = User.create!(identifier: identifier)

      expect(result).to eq(created_by_other_thread)
    end
  end
end
