import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["quantity", "subtotal"]
  static values = { price: Number }

  connect() {
    this.updateSubtotal()
  }

  updateSubtotal() {
    if (this.hasSubtotalTarget && this.hasQuantityTarget) {
      const quantity = parseInt(this.quantityTarget.value) || 0
      const subtotal = this.priceValue * quantity
      this.subtotalTarget.textContent = this.formatCurrency(subtotal)
    }
  }

  increment(event) {
    event.preventDefault()
    const input = this.quantityTarget
    input.value = parseInt(input.value) + 1
    this.updateSubtotal()
  }

  decrement(event) {
    event.preventDefault()
    const input = this.quantityTarget
    const newValue = parseInt(input.value) - 1
    if (newValue >= 1) {
      input.value = newValue
      this.updateSubtotal()
    }
  }

  validateQuantity() {
    const input = this.quantityTarget
    let value = parseInt(input.value)
    
    if (isNaN(value) || value < 1) {
      value = 1
    }
    
    input.value = value
    this.updateSubtotal()
  }

  formatCurrency(amount) {
    return new Intl.NumberFormat('it-IT', {
      style: 'currency',
      currency: 'EUR'
    }).format(amount)
  }
}

