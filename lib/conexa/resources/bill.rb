# frozen_string_literal: true

module Conexa
  # Bill resource (Despesa)
  #
  # Editing goes through the normal Model path: change attributes and call
  # {#save}, which sends only the changed ones as +PATCH /bill/:id+.
  #
  # @example Edit a bill
  #   bill = Conexa::Bill.find(1337)
  #   bill.due_date = '2026-09-15'
  #   bill.save
  #
  # @example Settle a bill partially
  #   result = Conexa::Bill.settle(1337, settlement_date: '2026-09-15',
  #                                      paid_amount: 49.99, is_partial: true)
  #   result.remainder_bill_id # => id of the open bill for the rest, or nil
  #
  # == Error codes worth branching on (2026-12)
  #
  # * +BILL_02+ cost-center percentages must sum to 100
  # * +BILL_03+ the payment could not be registered
  # * +BILL_04+ only an open bill can be settled
  # * +BILL_05+ installments exceed the payment method's maximum
  # * +BILL_06+ the installments' sum differs from the bill amount
  # * +BILL_07+ the cost centers could not be assigned
  # * +BILL_08+ amount or account of an already paid bill cannot change
  #
  # @!attribute [r] bill_id
  #   @return [Integer] Bill ID (also accessible as #id)
  class Bill < Model
    primary_key_attribute :bill_id

    # Settle this bill manually (+PATCH /bill/:id/settle+).
    #
    # Moves money. Not safe to retry blindly: only a bill that is +unpaid+,
    # +scheduled+ or +received+ can be settled, so a second attempt after a
    # success fails, and after a timeout you cannot tell which happened without
    # reading the bill back. Branch on +e.api_error_codes+ for the 422 +BILL_xx+
    # codes (for example BILL_05, more instalments than the payment method
    # allows).
    #
    # With +is_partial: true+ and +paid_amount+ below the bill's amount, the API
    # settles this bill for the amount paid and opens a new bill for the
    # remainder.
    #
    # @param params [Hash]
    # @option params [String] :settlement_date required, yyyy-MM-dd
    # @option params [Hash, nil] :payment_method +{id:, installments_quantity:}+,
    #   both required when given
    # @option params [Integer] :account_id defaults to the bill's own account
    # @option params [Float] :paid_amount not negative; defaults to the bill amount
    # @option params [Boolean] :is_partial defaults to false
    # @option params [Boolean] :update_amount_on_excess when +paid_amount+ is
    #   above the bill amount, raise the amount to match; defaults to false
    # @return [ConexaObject] the API's answer, which carries +remainder_bill_id+
    #   (Integer, or nil when no remainder bill was created or the
    #   API sent no body). Unlike
    #   {Charge#settle} this is not +self+: the bill object is not refreshed.
    def settle(params = {})
      answer = Conexa::Request.patch(self.class.show_url(primary_key, "settle"), params: params).call(class_name)
      # An empty body decodes to nil, which would make `.remainder_bill_id` raise.
      answer || ConexaObject.new
    end

    class << self
      # Settle a bill by ID
      # @see #settle
      # @param id [Integer, String] bill ID
      # @param params [Hash]
      # @return [ConexaObject] carries +remainder_bill_id+
      def settle(id, params = {})
        find(id).settle(params)
      end
    end
  end
end
