# frozen_string_literal: true

module Conexa
  # Account resource (Conta Bancária)
  #
  # @example Find an account
  #   account = Conexa::Account.find(23)
  #   account.name  # => "Banco do Brasil"
  #
  # @example List accounts
  #   accounts = Conexa::Account.all(limit: 50)
  #
  # @!attribute [r] account_id
  #   @return [Integer] Account ID (also accessible as #id)
  # @!attribute [r] name
  #   @return [String] Account name
  # @!attribute [r] is_active
  #   @return [Boolean] Whether the account is active
  # @!attribute [r] balance
  #   @return [Float, nil] Current balance (2026-12)
  #
  class Account < Model
    primary_key_attribute :account_id

    # Stand-in for the resource class in a movements Result's query context, so
    # Result#next_page re-runs the movements query instead of GET /accounts.
    # @api private
    MovementsQuery = Struct.new(:account_id) do
      def find_by(params)
        Account.movements(account_id, params)
      end
    end

    # List this account's statement movements (+GET /account/:id/movements+).
    #
    # Paginated like +.all+: returns a {Conexa::Result} (+data+, +pagination+,
    # +next_page+). Defaults to +limit: 100, offset: 0+. Read-only.
    #
    # @param params [Hash]
    # @option params [String] :movement_date_from yyyy-MM-dd
    # @option params [String] :movement_date_to yyyy-MM-dd
    # @option params [String] :operation_date_from yyyy-MM-dd
    # @option params [String] :operation_date_to yyyy-MM-dd
    # @option params [String] :direction +all+, +in+ or +out+
    # @option params [String] :category statement category name: receiving method
    #   for charges, payment category for bills, deposit type, or +Transferência+
    # @option params [Integer, Boolean] :reconciled the docs example uses 1
    # @option params [Integer] :limit
    # @option params [Integer] :offset
    # @return [Conexa::Result] items are ConexaObjects with +type+ (charge, bill,
    #   transfer, deposit, withdrawal), +direction+, +amount+ (signed) and
    #   +reconciled+; the key matching +type+ holds the details, the other four
    #   are nil
    def movements(params = {})
      self.class.movements(primary_key, params)
    end

    class << self
      # List an account's movements by ID
      # @see #movements
      # @param id [Integer, String] account ID
      # @param params [Hash]
      # @return [Conexa::Result]
      def movements(id, params = {})
        id = id.to_s.strip if id.is_a?(String)
        raise RequestError, 'Invalid ID' unless id.present?

        params = extract_page_size_or_params(**params)

        result = Conexa::Request.get(show_url(id, "movements"), params: params).call(
          "account_movement",
          query_context: { resource_class: MovementsQuery.new(id), params: params }
        )
        return result if result.is_a?(Conexa::Result)

        Conexa::Result.new("data" => Array(result), "pagination" => nil)
      end

      def url(*params)
        ["/accounts", *params].join '/'
      end

      def show_url(*params)
        ["/account", *params].join '/'
      end
    end
  end
end
