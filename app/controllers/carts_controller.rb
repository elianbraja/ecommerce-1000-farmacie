class CartsController < ApplicationController
  before_action :set_cart_item, only: [:update_item, :remove_item]

  def show
    @cart = current_cart
    @cart_items = @cart.cart_items.includes(:product)
  end

  def add_item
    product = Product.find(params[:product_id])
    quantity = params[:quantity]&.to_i || 1

    current_cart_service.add_item(product, quantity)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("cart_counter", partial: "shared/cart_counter", locals: { cart: current_cart }),
          turbo_stream.replace("flash_messages", partial: "shared/flash", locals: { notice: "#{product.name} added to cart!" })
        ]
      end
      format.html { redirect_to request.referer || root_path, notice: "#{product.name} added to cart!" }
    end
  end

  def update_item
    quantity = params[:quantity].to_i

    if quantity > 0
      current_cart_service.update_item_quantity(@cart_item, quantity)
      message = "Quantity updated"
    else
      current_cart_service.remove_item(@cart_item)
      message = "Item removed from cart"
    end

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("cart_items", partial: "carts/cart_items", locals: { cart: current_cart }),
          turbo_stream.replace("cart_counter", partial: "shared/cart_counter", locals: { cart: current_cart })
        ]
      end
      format.html { redirect_to cart_path, notice: message }
    end
  end

  def remove_item
    product_name = @cart_item.product.name
    current_cart_service.remove_item(@cart_item)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("cart_items", partial: "carts/cart_items", locals: { cart: current_cart }),
          turbo_stream.replace("cart_counter", partial: "shared/cart_counter", locals: { cart: current_cart }),
          turbo_stream.replace("flash_messages", partial: "shared/flash", locals: { notice: "#{product_name} removed from cart" })
        ]
      end
      format.html { redirect_to cart_path, notice: "#{product_name} removed from cart" }
    end
  end

  def clear
    current_cart_service.clear

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("cart_items", partial: "carts/cart_items", locals: { cart: current_cart }),
          turbo_stream.replace("cart_counter", partial: "shared/cart_counter", locals: { cart: current_cart }),
          turbo_stream.replace("flash_messages", partial: "shared/flash", locals: { notice: "Cart cleared" })
        ]
      end
      format.html { redirect_to cart_path, notice: "Cart cleared" }
    end
  end

  private

  def set_cart_item
    @cart_item = current_cart.cart_items.find(params[:id])
  end
end

