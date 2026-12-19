# frozen_string_literal: true

module Conexa
  # Customer resource for managing clients in Conexa
  #
  # @example Create a customer (Legal Person - PJ)
  #   customer = Conexa::Customer.create(
  #     company_id: 3,
  #     name: 'Empresa ABC Ltda',
  #     legal_person: { cnpj: '99.557.155/0001-90' }
  #   )
  #
  # @example Retrieve a customer
  #   customer = Conexa::Customer.find(127)
  #   customer.name  # => "Empresa ABC Ltda"
  #
  # @example List customers
  #   customers = Conexa::Customer.all(company_id: [3], is_active: true)
  #
  # @!attribute [r] customer_id
  #   @return [Integer] Customer ID (also accessible as #id)
  # @!attribute [r] company_id
  #   @return [Integer] Company/Unit ID
  # @!attribute [r] name
  #   @return [String] Customer name
  # @!attribute [r] trade_name
  #   @return [String, nil] Trade name
  # @!attribute [r] has_login_access
  #   @return [Boolean] Whether customer has login access
  # @!attribute [r] is_active
  #   @return [Boolean] Whether customer is active
  # @!attribute [r] is_blocked
  #   @return [Boolean] Whether customer is blocked
  # @!attribute [r] is_juridical_person
  #   @return [Boolean] Whether customer is a legal person (PJ)
  # @!attribute [r] is_foreign
  #   @return [Boolean] Whether customer is a foreigner
  # @!attribute [r] legal_person
  #   @return [Hash, nil] Legal person data (cnpj, foundation_date, etc.)
  # @!attribute [r] natural_person
  #   @return [Hash, nil] Natural person data (cpf, birth_date, etc.)
  # @!attribute [r] origin
  #   @return [String, nil] How the customer was registered: API,
  #     ONLINE_CONTRACTING, IMPORT, PUBLIC_REGISTRATION or BROKER. nil when the
  #     origin was not recorded (2026-12).
  # @!attribute [r] cell_number
  #   @return [String, nil] Mobile number. +Customer.all(cell_number: ...)+ filters
  #     on it (partial match, 2026-12).
  # @!attribute [r] created_at
  #   @return [String, nil] Created at timestamp (W3C format)
  #
  # == Foreign customers: address country
  #
  # +POST /customer+ takes the foreigner's country as +address.countryCode+, an
  # ISO code such as "US" (2026-12). Earlier documentation called it
  # +address.country+. {#create} rewrites +address: { country: 'US' }+ to
  # +country_code+ with a deprecation warning, but only when the value is a
  # two-letter code. A country *name* ("United States") cannot be mapped to a
  # code without guessing, so it is sent untouched. Updates (+PATCH+) are never
  # rewritten: the 2026-12 documentation still lists +address.country+ there.
  # Responses still carry +address.country+.
  #
  class Customer < Model
    primary_key_attribute :customer_id

    # @see Model#create
    def create
      translate_address_country!
      super
    end

    # @return [Array<String>] Phone numbers (empty array if null)
    def phones
      @attributes['phones'] || []
    end

    # @return [Array<String>] Message emails (empty array if null)
    def emails_message
      @attributes['emails_message'] || []
    end

    # @return [Array<String>] Financial emails (empty array if null)
    def emails_financial_messages
      @attributes['emails_financial_messages'] || []
    end

    # @return [Array<Integer>] Tag IDs (empty array if null)
    def tags_id
      @attributes['tags_id'] || []
    end

    # @return [Address, nil] Customer address
    def address
      return nil unless @attributes['address']
      Address.new(@attributes['address'])
    end

    # List persons (requesters) for this customer
    # @return [Result] List of persons
    def persons
      Conexa::Person.all(customer_id: id, limit: 100)
    end

    # List contracts for this customer
    # @return [Result] List of contracts
    def contracts
      Conexa::Contract.all(customer_id: [id], limit: 100)
    end

    # List charges for this customer
    # @return [Result] List of charges
    def charges
      Conexa::Charge.all(customer_id: [id], limit: 100)
    end

    class << self
      # List persons (requesters) for a customer without fetching the customer first
      # @param customer_id [Integer] Customer ID
      # @return [Result] List of persons
      def persons(customer_id)
        Conexa::Person.all(customer_id: customer_id, limit: 100)
      end

      # List contracts for a customer without fetching the customer first
      # @param customer_id [Integer] Customer ID
      # @return [Result] List of contracts
      def contracts(customer_id)
        Conexa::Contract.all(customer_id: [customer_id], limit: 100)
      end

      # List charges for a customer without fetching the customer first
      # @param customer_id [Integer] Customer ID
      # @return [Result] List of charges
      def charges(customer_id)
        Conexa::Charge.all(customer_id: [customer_id], limit: 100)
      end
    end

    private

    # `address.country` -> `address.countryCode` for POST, when unambiguous: the
    # caller gave no `country_code` and the value is a two-letter ISO code.
    def translate_address_country!
      address = @attributes["address"]
      return unless address.respond_to?(:attributes)

      attrs = address.attributes
      country = attrs["country"]
      return unless country.is_a?(String) && country.match?(/\A[A-Za-z]{2}\z/)
      return if attrs.key?("country_code")

      warn_address_country
      attrs["country_code"] = country.upcase
      attrs.delete("country")
    end

    def warn_address_country
      self.class.deprecate(:address_country,
                           "`address.country` foi substituído por `address.country_code` (código " \
                           "ISO, ex.: \"US\") em POST /customer na documentação da API v2 de " \
                           "2026-12. O valor foi convertido; atualize o código chamador. A " \
                           "conversão será removida em conexa 0.4.0.")
    end
  end
end
