module ApplicationHelper
  def format_price(price)
    number_to_currency(price, unit: "€", format: "%n %u", precision: 2, delimiter: ".", separator: ",")
  end
end
