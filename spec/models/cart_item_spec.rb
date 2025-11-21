RSpec.describe CartItem do
  describe 'model' do
    it { is_expected.to have_db_column(:cart_id).of_type(:integer).with_options(null: false) }
    it { is_expected.to have_db_column(:product_id).of_type(:integer).with_options(null: false) }
    it { is_expected.to have_db_column(:quantity).of_type(:integer).with_options(null: false) }
    it { is_expected.to have_db_column(:price).of_type(:decimal).with_options(null: false, precision: 9, scale: 2) }
    it { is_expected.to have_db_column(:created_at).of_type(:datetime).with_options(null: false) }
    it { is_expected.to have_db_column(:updated_at).of_type(:datetime).with_options(null: false) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:cart).required }
    it { is_expected.to belong_to(:product).required }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:quantity) }
    it { is_expected.to validate_numericality_of(:quantity).only_integer.is_greater_than(0) }
    it { is_expected.to validate_presence_of(:price) }
    it { is_expected.to validate_numericality_of(:price).is_greater_than(0) }
  end

  describe '#subtotal' do
    it 'calculates the subtotal correctly' do
      cart = Cart.create!
      product = Product.create!(name: 'Product', description: 'Desc', image_url: 'img.png', selling_price: 10.00)
      cart_item = cart.cart_items.create!(product: product, quantity: 3, price: 10.00)

      expect(cart_item.subtotal).to eq(30.00)
    end

    it 'returns correct subtotal for quantity of 1' do
      cart = Cart.create!
      product = Product.create!(name: 'Product', description: 'Desc', image_url: 'img.png', selling_price: 15.50)
      cart_item = cart.cart_items.create!(product: product, quantity: 1, price: 15.50)

      expect(cart_item.subtotal).to eq(15.50)
    end
  end
end
