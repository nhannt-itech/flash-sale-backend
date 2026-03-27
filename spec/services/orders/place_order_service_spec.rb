describe Orders::PlaceOrderService do
  subject(:result) { described_class.call(params) }

  let(:product) { create(:product) }
  let(:params)  { { email: "buyer@example.com", product_id: product.id, quantity: 2, total_amount: product.price * 2, unit_price: product.price } }

  before do
    allow(RED_LOCK).to receive(:lock).and_yield(true)
    allow(Orders::CancelExpiredJob).to receive(:perform_in)
  end

  describe "successful order placement" do
    before { create(:stock, storable: product, quantity: 10) }

    it "returns a success result with :created status" do
      expect(result).to be_success
      expect(result.status).to eq(:created)
    end

    it "creates a user when one does not exist" do
      expect { result }.to change(User, :count).by(1)
    end

    it "reuses an existing user" do
      create(:user, identifier: "buyer@example.com")
      expect { result }.not_to change(User, :count)
    end

    it "decrements stock by the requested quantity" do
      expect { result }.to change { product.stock.reload.quantity }.from(10).to(8)
    end

    it "creates an order associated with the correct user" do
      expect { result }.to change(Order, :count).by(1)
      expect(result.data.user.identifier).to eq("buyer@example.com")
    end

    it "acquires a stock-scoped lock" do
      result

      expect(RED_LOCK).to have_received(:lock).with(
        "lock:stock:product:#{product.id}",
        Orders::PlaceOrderService::LOCK_TTL,
        retry_count: 10,
        retry_delay: 200
      )
    end

    it "schedules an automatic cancellation job after the expiry period" do
      result

      expect(Orders::CancelExpiredJob).to have_received(:perform_in).with(
        Order::PAYMENT_TIMEOUT,
        result.data.id
      )
    end
  end

  describe "when the lock cannot be acquired" do
    before do
      create(:stock, storable: product, quantity: 10)
      allow(RED_LOCK).to receive(:lock).and_yield(false)
    end

    it "returns a conflict failure" do
      expect(result).to be_failure
      expect(result.status).to eq(:conflict)
      expect(result.errors).to include("High traffic on this item. Please try again shortly.")
    end

    it "does not modify stock or create an order" do
      expect { result }.to(
        not_change { product.stock.reload.quantity }
        .and not_change(Order, :count)
      )
    end
  end

  shared_examples "returning insufficient stock error" do
    it "returns a unprocessable_content failure" do
      expect(result).to be_failure
      expect(result.status).to eq(:unprocessable_content)
      expect(result.errors).to include("Insufficient stock.")
    end
  end

  describe "when stock is insufficient" do
    context "when during initial validation" do
      before { create(:stock, storable: product, quantity: 1) }

      it_behaves_like "returning insufficient stock error"
    end

    context "when during reservation (race condition)" do
      before do
        create(:stock, storable: product, quantity: 10)
        allow(Stocks::ReserveService).to receive(:call).and_raise(::Stocks::ReserveService::InsufficientStockError)
      end

      it_behaves_like "returning insufficient stock error"
    end
  end

  describe "transaction atomicity" do
    before do
      create(:stock, storable: product, quantity: 10)
      allow(Orders::CreateRecordService).to receive(:call)
        .and_raise(ActiveRecord::RecordInvalid)
    end

    it "does not create an order" do
      expect { result rescue nil }.not_to change(Order, :count)
    end

    it "rolls back the stock reservation" do
      expect { result rescue nil }.not_to change { product.stock.reload.quantity }
    end
  end
end
