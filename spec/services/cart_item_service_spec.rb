require 'rails_helper'

RSpec.describe CartItemService do
  let(:cart) { Cart.create! }
  let(:product) do
    Product.create!(
      name: 'Test Product',
      description: 'Test Description',
      image_url: 'products/cake-big.png',
      selling_price: 10.00
    )
  end

  describe '.create_item' do
    context 'with valid parameters' do
      it 'creates a new cart item' do
        expect {
          described_class.create_item(cart, product, 3)
        }.to change { cart.cart_items.count }.by(1)
      end

      it 'sets the correct attributes' do
        service = described_class.create_item(cart, product, 3)
        cart_item = service.cart_item

        expect(cart_item.product).to eq(product)
        expect(cart_item.quantity).to eq(3)
        expect(cart_item.price).to eq(product.selling_price)
        expect(cart_item.cart).to eq(cart)
      end

      it 'returns a CartItemService instance' do
        service = described_class.create_item(cart, product, 2)
        expect(service).to be_a(CartItemService)
      end

      it 'persists the cart item to the database' do
        service = described_class.create_item(cart, product, 1)
        expect(service.cart_item).to be_persisted
      end
    end

    context 'with quantity of 1' do
      it 'creates cart item with quantity 1' do
        service = described_class.create_item(cart, product, 1)
        expect(service.cart_item.quantity).to eq(1)
      end
    end
  end

  describe '#initialize' do
    let(:cart_item) { cart.cart_items.create!(product: product, quantity: 2, price: product.selling_price) }

    it 'sets the cart_item attribute' do
      service = described_class.new(cart_item)
      expect(service.cart_item).to eq(cart_item)
    end
  end

  describe '#update_quantity' do
    let!(:cart_item) { cart.cart_items.create!(product: product, quantity: 2, price: product.selling_price) }
    subject(:service) { described_class.new(cart_item) }

    context 'with positive quantity' do
      it 'updates the cart item quantity' do
        service.update_quantity(5)
        expect(cart_item.reload.quantity).to eq(5)
      end

      it 'returns self' do
        result = service.update_quantity(3)
        expect(result).to eq(service)
      end
    end

    context 'with quantity of 1' do
      it 'updates to quantity 1' do
        service.update_quantity(1)
        expect(cart_item.reload.quantity).to eq(1)
      end
    end

    context 'with quantity of 0' do
      it 'removes the cart item' do
        expect {
          service.update_quantity(0)
        }.to change { cart.cart_items.count }.by(-1)
      end

      it 'returns nil' do
        result = service.update_quantity(0)
        expect(result).to be_nil
      end

      it 'destroys the cart item record' do
        service.update_quantity(0)
        expect(CartItem.exists?(cart_item.id)).to be false
      end
    end

    context 'with negative quantity' do
      it 'removes the cart item' do
        expect {
          service.update_quantity(-5)
        }.to change { cart.cart_items.count }.by(-1)
      end

      it 'returns nil' do
        result = service.update_quantity(-1)
        expect(result).to be_nil
      end
    end
  end

  describe '#remove' do
    let!(:cart_item) { cart.cart_items.create!(product: product, quantity: 2, price: product.selling_price) }
    subject(:service) { described_class.new(cart_item) }

    it 'destroys the cart item' do
      expect {
        service.remove
      }.to change { cart.cart_items.count }.by(-1)
    end

    it 'removes the cart item from the database' do
      service.remove
      expect(CartItem.exists?(cart_item.id)).to be false
    end

    it 'returns nil' do
      result = service.remove
      expect(result).to be_nil
    end
  end
end
