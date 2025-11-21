RSpec.describe Product do
  describe 'model' do
    it { is_expected.to have_db_column(:name).of_type(:string).with_options(null: false) }
    it { is_expected.to have_db_column(:image_url).of_type(:string).with_options(null: false) }
    it { is_expected.to have_db_column(:description).of_type(:text).with_options(null: false) }
    it { is_expected.to have_db_column(:selling_price).of_type(:decimal).with_options(null: false, precision: 9, scale: 2) }
    it { is_expected.to have_db_column(:created_at).of_type(:datetime).with_options(null: false) }
    it { is_expected.to have_db_column(:updated_at).of_type(:datetime).with_options(null: false) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:cart_items) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:image_url) }
    it { is_expected.to validate_presence_of(:selling_price) }
    it { is_expected.to validate_numericality_of(:selling_price).is_greater_than(0) }
  end

  describe 'factory' do
    it 'creates a valid product' do
      product = Product.create!(
        name: 'Test Product',
        description: 'Test Description',
        image_url: 'test.png',
        selling_price: 10.99
      )

      expect(product).to be_persisted
      expect(product.name).to eq('Test Product')
      expect(product.selling_price).to eq(10.99)
    end
  end
end
