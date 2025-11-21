require 'rails_helper'

RSpec.describe 'Products', type: :request do
  describe 'GET /products' do
    it 'returns a successful response' do
      get products_path
      expect(response).to have_http_status(:success)
    end

    it 'displays all products' do
      product1 = Product.create!(name: 'Product 1', description: 'Desc 1', image_url: 'products/cake-big.png', selling_price: 10.00)
      product2 = Product.create!(name: 'Product 2', description: 'Desc 2', image_url: 'products/cake-slice.png', selling_price: 20.00)

      get products_path

      expect(response.body).to include(product1.name)
      expect(response.body).to include(product2.name)
    end
  end

  describe 'GET /products/:id' do
    let(:product) { Product.create!(name: 'Test Product', description: 'Test Desc', image_url: 'products/candy-green.png', selling_price: 15.00) }

    it 'returns a successful response' do
      get product_path(product)
      expect(response).to have_http_status(:success)
    end

    it 'displays the product details' do
      get product_path(product)
      expect(response.body).to include(product.name)
      expect(response.body).to include(product.description)
    end
  end
end
