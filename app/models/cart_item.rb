class CartItem < ApplicationRecord
  belongs_to :cart, optional: false
  belongs_to :product, optional: false

  validates :quantity, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :price, presence: true, numericality: { greater_than: 0 }

  def subtotal
    price * quantity
  end
end
