require 'rails_helper'

RSpec.describe 'Carts', type: :request do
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

  describe 'GET /cart' do
    context 'when cart is empty' do
      it 'returns a successful response' do
        get cart_path
        expect(response).to have_http_status(:success)
      end
    end

    context 'when cart has items' do
      before do
        post add_item_cart_path, params: { product_id: product.id, quantity: 2 }
      end

      it 'displays cart items' do
        get cart_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include(product.name)
      end
    end
  end

  describe 'POST /cart/add_item' do
    context 'with valid parameters' do
      it 'adds a product to the cart' do
        expect {
          post add_item_cart_path, params: { product_id: product.id, quantity: 2 }
        }.to change { Cart.count }.by(1)
          .and change { CartItem.count }.by(1)

        cart_item = Cart.last.cart_items.last
        expect(cart_item.product).to eq(product)
        expect(cart_item.quantity).to eq(2)
        expect(cart_item.price).to eq(product.selling_price)
      end

      it 'redirects and shows success notice' do
        post add_item_cart_path, params: { product_id: product.id, quantity: 1 }

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("#{product.name} added to cart!")
      end
    end

    context 'when quantity is not specified' do
      it 'defaults to quantity of 1' do
        post add_item_cart_path, params: { product_id: product.id }

        cart_item = Cart.last.cart_items.last
        expect(cart_item.quantity).to eq(1)
      end
    end

    context 'when product already exists in cart' do
      before do
        post add_item_cart_path, params: { product_id: product.id, quantity: 2 }
      end

      it 'increments the quantity instead of creating new item' do
        expect {
          post add_item_cart_path, params: { product_id: product.id, quantity: 3 }
        }.to change { Cart.last.cart_items.count }.by(0)
          .and change { Cart.last.cart_items.first.quantity }.from(2).to(5)
      end
    end
  end

  describe 'PATCH /cart_items/:id/update_item' do
    let(:cart) { Cart.create! }
    let!(:cart_item) do
      cart.cart_items.create!(
        product: product,
        quantity: 2,
        price: product.selling_price
      )
    end

    before do
      stub_cart_session(cart)
    end

    context 'with valid quantity' do
      it 'updates the cart item quantity' do
        patch update_item_cart_item_path(cart_item), params: { quantity: 5 }

        expect(cart_item.reload.quantity).to eq(5)
        expect(response).to redirect_to(cart_path)
      end
    end

    context 'with different quantity' do
      it 'updates correctly and shows notice' do
        patch update_item_cart_item_path(cart_item), params: { quantity: 3 }

        expect(response).to redirect_to(cart_path)
        follow_redirect!
        expect(response.body).to include('Quantity updated')
      end
    end
  end

  describe 'DELETE /cart_items/:id/remove_item' do
    let(:cart) { Cart.create! }
    let!(:cart_item) do
      cart.cart_items.create!(
        product: product,
        quantity: 1,
        price: product.selling_price
      )
    end

    before do
      stub_cart_session(cart)
    end

    it 'removes the cart item from the cart' do
      expect {
        delete remove_item_cart_item_path(cart_item)
      }.to change { cart.cart_items.count }.by(-1)
    end

    it 'redirects with success notice' do
      delete remove_item_cart_item_path(cart_item)

      expect(response).to redirect_to(cart_path)
      follow_redirect!
      expect(response.body).to include("#{product.name} removed from cart")
    end
  end

  describe 'DELETE /cart/clear' do
    let(:cart) { Cart.create! }

    before do
      cart.cart_items.create!(product: product, quantity: 1, price: product.selling_price)
      cart.cart_items.create!(product: product2, quantity: 2, price: product2.selling_price)
      stub_cart_session(cart)
    end

    it 'removes all items from the cart' do
      expect {
        delete clear_cart_path
      }.to change { cart.cart_items.count }.from(2).to(0)
    end

    it 'redirects with success notice' do
      delete clear_cart_path

      expect(response).to redirect_to(cart_path)
      follow_redirect!
      expect(response.body).to include('Cart cleared')
    end
  end

  private

  def stub_cart_session(cart)
    allow_any_instance_of(CartsController).to receive(:current_cart).and_return(cart)
    allow_any_instance_of(CartsController).to receive(:current_cart_service).and_return(CartService.new(cart))
  end
end
