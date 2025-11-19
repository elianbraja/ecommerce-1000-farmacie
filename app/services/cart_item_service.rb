class CartItemService
  attr_reader :cart_item

  def initialize(cart_item)
    @cart_item = cart_item
  end

  def self.create_item(cart, product, quantity)
    cart_item = cart.cart_items.build(
      product: product,
      quantity: quantity,
      price: product.selling_price
    )
    cart_item.save!
    new(cart_item)
  end

  def update_quantity(new_quantity)
    if new_quantity <= 0
      remove
    else
      cart_item.update!(quantity: new_quantity)
      self
    end
  end

  def remove
    cart_item.destroy
    nil
  end
end

