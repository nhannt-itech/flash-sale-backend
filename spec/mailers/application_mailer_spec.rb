# frozen_string_literal: true

describe ApplicationMailer do
  let(:test_mailer) do
    Class.new(described_class) do
      def test_email
        mail(to: 'to@example.com', subject: 'Test Subject') do |format|
          format.text { render plain: 'Hello' }
        end
      end
    end
  end

  describe 'default settings' do
    let(:mail) { test_mailer.test_email }

    it "has the correct default 'from' address" do
      expect(mail.from).to eq(['from@example.com'])
    end

    it "uses the 'mailer' layout" do
      expect(test_mailer._layout).to eq('mailer')
    end
  end
end
