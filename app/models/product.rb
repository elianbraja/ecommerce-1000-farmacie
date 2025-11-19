class Product < ApplicationRecord
  has_many :cart_items

  validates :name, presence: true
  validates :description, presence: true
  validates :image_url, presence: true
  validates :selling_price, presence: true, numericality: { greater_than: 0 }
end
