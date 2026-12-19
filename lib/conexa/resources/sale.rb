# frozen_string_literal: true

module Conexa
  # Sale resource for one-time sales
  #
  # @example Create a sale
  #   sale = Conexa::Sale.create(
  #     customer_id: 450,
  #     product_id: 2521,
  #     quantity: 1,
  #     amount: 80.99
  #   )
  #
  # @example List sales
  #   sales = Conexa::Sale.all(customer_id: [450], status: 'notBilled', limit: 50)
  #
  # @!attribute [r] sale_id
  #   @return [Integer] Sale ID (also accessible as #id)
  # @!attribute [r] customer_id
  #   @return [Integer] Customer ID
  # @!attribute [r] requester_id
  #   @return [Integer, nil] Requester ID
  # @!attribute [r] product
  #   @return [Product] The product, an object with +id+, +name+, +description+
  #     and +company_id+. Replaced the flat +productId+ in the 2026-12
  #     documentation of +GET /sale/:id+ and +GET /sales+.
  # @!attribute [r] product_id
  #   @return [Integer, nil] Derived from +product.id+ when the API sends no
  #     +productId+; see {#product_id}. +PATCH /sale/:id+ still answers +productId+.
  # @!attribute [r] seller_id
  #   @return [Integer, nil] Seller (user) ID
  # @!attribute [r] status
  #   @return [String] Status: paid, billed, cancelled, notBilled,
  #     deductedFromQuota, billedCancelled, billedNegociated, partiallyPaid
  # @!attribute [r] quantity
  #   @return [Integer] Quantity
  # @!attribute [r] amount
  #   @return [Float] Final amount
  # @!attribute [r] original_amount
  #   @return [Float] Original amount before discount
  # @!attribute [r] discount_value
  #   @return [Float] Discount value
  # @!attribute [r] reference_date
  #   @return [String] Reference date (W3C format)
  # @!attribute [r] notes
  #   @return [String, nil] Notes
  # @!attribute [r] created_at
  #   @return [String, nil] Created at timestamp
  # @!attribute [r] updated_at
  #   @return [String] Updated at timestamp
  #
  class Sale < Model
    primary_key_attribute :sale_id

    # The product ID, whichever shape the API used: a flat +productId+ (older
    # responses, still the answer of +PATCH /sale/:id+) or the +product+ object
    # of 2026-12 (+GET /sale/:id+, +GET /sales+).
    # @return [Integer, nil]
    def product_id
      return @attributes['product_id'] if @attributes.key?('product_id')

      product = @attributes['product']
      product.respond_to?(:id) ? product.id : nil
    end

    # Check if sale is billed
    # @return [Boolean]
    def billed?
      status == 'billed'
    end

    # Check if sale is paid
    # @return [Boolean]
    def paid?
      status == 'paid'
    end

    # Check if sale can be edited
    # @return [Boolean]
    def editable?
      status == 'notBilled'
    end

    class << self
      def url(*params)
        ["/sales", *params].join '/'
      end

      def show_url(*params)
        ["/sale", *params].join '/'
      end
    end
  end
end
