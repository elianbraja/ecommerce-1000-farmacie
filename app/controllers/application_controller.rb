class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_cart, :current_cart_service

  private

  def current_cart
    @current_cart ||= current_cart_service.cart
  end

  def current_cart_service
    @current_cart_service ||= CartService.find_or_create_by_session(session)
  end
end
