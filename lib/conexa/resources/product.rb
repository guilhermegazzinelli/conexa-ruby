# frozen_string_literal: true

module Conexa
  # Product resource (read-only for listing/retrieving)
  #
  # The new API v2 also supports POST /product and DELETE /product/:id.
  #
  # @example Find a product
  #   product = Conexa::Product.find(100)
  #   product.name  # => "Mensalidade"
  #
  # @example List products
  #   products = Conexa::Product.all(company_id: [3], limit: 50)
  #
  # @example Create a product
  #   product = Conexa::Product.create(name: 'Novo Produto', company_id: 3)
  #
  # @example Delete a product
  #   Conexa::Product.destroy(100)
  #
  # @!attribute [r] product_id
  #   @return [Integer] Product ID (also accessible as #id)
  # @!attribute [r] name
  #   @return [String] Product name
  # @!attribute [r] description
  #   @return [String, nil] Product description
  # @!attribute [r] price
  #   @return [Float] Price
  # @!attribute [r] active
  #   @return [Boolean] Whether the product is active. The API names this field
  #     +active+ (not +isActive+, which is only the listing filter), so
  #     +product.is_active+ is always nil.
  # @!attribute [r] is_customer_consumable
  #   @return [Boolean] Consumable in the customer area
  # @!attribute [r] is_default_product
  #   @return [Boolean] Whether this is a system default product (2026-12)
  # @!attribute [r] company_id
  #   @return [Integer] Company/Unit ID
  # @!attribute [r] cost_center_id
  #   @return [Integer] Cost center ID
  # @!attribute [r] service_category_id
  #   @return [Integer] Service category ID. Replaced +categoryId+ in the 2026-12
  #     documentation; see {#service_category_id}.
  #
  class Product < Model
    primary_key_attribute :product_id

    # The product's service category ID.
    #
    # The 2026-12 documentation renamed the response field +categoryId+ to
    # +serviceCategoryId+. This reads the new name and falls back to the old one,
    # so code works whichever a given tenant still sends. +false+/+nil+ under the
    # new name is an answer, so the fallback keys on presence, not truthiness.
    # @return [Integer, nil]
    def service_category_id
      return @attributes["service_category_id"] if @attributes.key?("service_category_id")

      @attributes["category_id"]
    end

    # @deprecated Use {#service_category_id}.
    # @return [Integer, nil]
    def category_id
      self.class.deprecate(:category_id,
                           "`Product#category_id` foi renomeado para `service_category_id` na " \
                           "documentação da API v2 de 2026-12 (`categoryId` -> `serviceCategoryId`). " \
                           "O alias será removido em conexa 0.4.0.")
      service_category_id
    end
  end
end
