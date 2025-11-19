class CartService
  attr_reader :cart

  def initialize(cart)
    @cart = cart
  end

  def self.find_or_create_by_session(session)
    cart = if session[:cart_id]
             Cart.find_by(id: session[:cart_id])
           end

    unless cart
      cart = Cart.create!
      session[:cart_id] = cart.id
    end

    new(cart)
  end

  def add_item(product, quantity = 1)
    existing_item = cart.cart_items.find_by(product: product)

    if existing_item
      CartItemService.new(existing_item).update_quantity(existing_item.quantity + quantity)
    else
      CartItemService.create_item(cart, product, quantity)
    end
  end

  def update_item_quantity(cart_item, quantity)
    CartItemService.new(cart_item).update_quantity(quantity)
  end

  def remove_item(cart_item)
    CartItemService.new(cart_item).remove
  end

  def clear
    cart.cart_items.destroy_all
  end
end

