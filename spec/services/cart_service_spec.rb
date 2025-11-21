require 'rails_helper'

RSpec.describe CartService do
  let(:cart) { Cart.create! }
  let(:product) do
    Product.create!(
      name: 'Test Product',
      description: 'Test Description',
      image_url: 'products/cake-big.png',
      selling_price: 10.00
    )
  end
  let(:product2) do
    Product.create!(
      name: 'Another Product',
      description: 'Another Description',
      image_url: 'products/cake-slice.png',
      selling_price: 15.00
    )
  end

  describe '.find_or_create_by_session' do
    let(:session) { {} }

    context 'when cart_id exists in session and cart exists' do
      let!(:existing_cart) { Cart.create! }

      before do
        session[:cart_id] = existing_cart.id
      end

      it 'returns a CartService with the existing cart' do
        service = described_class.find_or_create_by_session(session)

        expect(service).to be_a(CartService)
        expect(service.cart).to eq(existing_cart)
      end

      it 'does not create a new cart' do
        expect {
          described_class.find_or_create_by_session(session)
        }.not_to change { Cart.count }
      end
    end

    context 'when cart_id exists in session but cart does not exist' do
      before do
        session[:cart_id] = 99999
      end

      it 'creates a new cart' do
        expect {
          described_class.find_or_create_by_session(session)
        }.to change { Cart.count }.by(1)
      end

      it 'updates the session with new cart id' do
        service = described_class.find_or_create_by_session(session)
        expect(session[:cart_id]).to eq(service.cart.id)
      end
    end

    context 'when cart_id does not exist in session' do
      it 'creates a new cart' do
        expect {
          described_class.find_or_create_by_session(session)
        }.to change { Cart.count }.by(1)
      end

      it 'sets the cart_id in session' do
        service = described_class.find_or_create_by_session(session)
        expect(session[:cart_id]).to eq(service.cart.id)
      end

      it 'returns a CartService instance' do
        service = described_class.find_or_create_by_session(session)
        expect(service).to be_a(CartService)
      end
    end
  end

  describe '#initialize' do
    it 'sets the cart attribute' do
      service = described_class.new(cart)
      expect(service.cart).to eq(cart)
    end
  end

  describe '#add_item' do
    subject(:service) { described_class.new(cart) }

    context 'when product is not in cart' do
      it 'creates a new cart item' do
        expect {
          service.add_item(product, 2)
        }.to change { cart.cart_items.count }.by(1)
      end

      it 'sets the correct quantity' do
        service.add_item(product, 3)
        cart_item = cart.cart_items.last

        expect(cart_item.quantity).to eq(3)
        expect(cart_item.product).to eq(product)
        expect(cart_item.price).to eq(product.selling_price)
      end

      it 'defaults to quantity of 1 when not specified' do
        service.add_item(product)
        expect(cart.cart_items.last.quantity).to eq(1)
      end
    end

    context 'when product already exists in cart' do
      before do
        cart.cart_items.create!(product: product, quantity: 2, price: product.selling_price)
      end

      it 'does not create a new cart item' do
        expect {
          service.add_item(product, 3)
        }.not_to change { cart.cart_items.count }
      end

      it 'increments the existing quantity' do
        service.add_item(product, 3)
        expect(cart.cart_items.first.quantity).to eq(5)
      end
    end
  end

  describe '#update_item_quantity' do
    subject(:service) { described_class.new(cart) }
    let!(:cart_item) { cart.cart_items.create!(product: product, quantity: 2, price: product.selling_price) }

    context 'with valid quantity' do
      it 'updates the cart item quantity' do
        service.update_item_quantity(cart_item, 5)
        expect(cart_item.reload.quantity).to eq(5)
      end
    end

    context 'with quantity of 0' do
      it 'removes the cart item' do
        expect {
          service.update_item_quantity(cart_item, 0)
        }.to change { cart.cart_items.count }.by(-1)
      end
    end

    context 'with negative quantity' do
      it 'removes the cart item' do
        expect {
          service.update_item_quantity(cart_item, -1)
        }.to change { cart.cart_items.count }.by(-1)
      end
    end
  end

  describe '#remove_item' do
    subject(:service) { described_class.new(cart) }
    let!(:cart_item) { cart.cart_items.create!(product: product, quantity: 2, price: product.selling_price) }

    it 'removes the cart item' do
      expect {
        service.remove_item(cart_item)
      }.to change { cart.cart_items.count }.by(-1)
    end

    it 'destroys the cart item record' do
      service.remove_item(cart_item)
      expect(CartItem.exists?(cart_item.id)).to be false
    end
  end

  describe '#clear' do
    subject(:service) { described_class.new(cart) }

    before do
      cart.cart_items.create!(product: product, quantity: 1, price: product.selling_price)
      cart.cart_items.create!(product: product2, quantity: 2, price: product2.selling_price)
    end

    it 'removes all cart items' do
      expect {
        service.clear
      }.to change { cart.cart_items.count }.from(2).to(0)
    end

    it 'destroys all cart item records' do
      service.clear
      expect(cart.cart_items.reload).to be_empty
    end
  end
end
