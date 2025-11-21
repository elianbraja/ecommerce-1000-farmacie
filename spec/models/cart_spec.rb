RSpec.describe Cart do
  describe 'model' do
    it { is_expected.to have_db_column(:created_at).of_type(:datetime).with_options(null: false) }
    it { is_expected.to have_db_column(:updated_at).of_type(:datetime).with_options(null: false) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:cart_items).dependent(:destroy) }
    it { is_expected.to have_many(:products).through(:cart_items) }
  end

  describe '#total_price' do
    it 'calculates the total price of all cart items' do
      cart = Cart.create!
      product1 = Product.create!(name: 'Product 1', description: 'Desc 1', image_url: 'img1.png', selling_price: 10.00)
      product2 = Product.create!(name: 'Product 2', description: 'Desc 2', image_url: 'img2.png', selling_price: 15.00)

      cart.cart_items.create!(product: product1, quantity: 2, price: 10.00)
      cart.cart_items.create!(product: product2, quantity: 1, price: 15.00)

      expect(cart.total_price).to eq(35.00)
    end

    it 'returns 0 for an empty cart' do
      cart = Cart.create!
      expect(cart.total_price).to eq(0)
    end
  end

  describe '#total_items' do
    it 'calculates the total quantity of all cart items' do
      cart = Cart.create!
      product1 = Product.create!(name: 'Product 1', description: 'Desc 1', image_url: 'img1.png', selling_price: 10.00)
      product2 = Product.create!(name: 'Product 2', description: 'Desc 2', image_url: 'img2.png', selling_price: 15.00)

      cart.cart_items.create!(product: product1, quantity: 2, price: 10.00)
      cart.cart_items.create!(product: product2, quantity: 3, price: 15.00)

      expect(cart.total_items).to eq(5)
    end

    it 'returns 0 for an empty cart' do
      cart = Cart.create!
      expect(cart.total_items).to eq(0)
    end
  end

  describe '#empty?' do
    it 'returns true when cart has no items' do
      cart = Cart.create!
      expect(cart.empty?).to be true
    end

    it 'returns false when cart has items' do
      cart = Cart.create!
      product = Product.create!(name: 'Product', description: 'Desc', image_url: 'img.png', selling_price: 10.00)
      cart.cart_items.create!(product: product, quantity: 1, price: 10.00)

      expect(cart.empty?).to be false
    end
  end
end
