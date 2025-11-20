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
    
    current_cart_service.update_item_quantity(@cart_item, quantity)
    
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("cart_item_#{@cart_item.id}", partial: "carts/cart_item", locals: { item: @cart_item }),
          turbo_stream.replace("cart_totals", partial: "carts/cart_totals", locals: { cart: current_cart }),
          turbo_stream.replace("cart_counter", partial: "shared/cart_counter", locals: { cart: current_cart })
        ]
      end
      format.html { redirect_to cart_path, notice: "Quantity updated" }
    end
  end

  def remove_item
    product_name = @cart_item.product.name
    item_id = @cart_item.id
    current_cart_service.remove_item(@cart_item)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove("cart_item_#{item_id}"),
          turbo_stream.replace("cart_totals", partial: "carts/cart_totals", locals: { cart: current_cart }),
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

