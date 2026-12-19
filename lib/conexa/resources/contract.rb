# frozen_string_literal: true

module Conexa
  # Contract resource for recurring billing contracts
  #
  # == Creating a contract
  #
  # Required: +plan_id+, +customer_id+, +payment_frequency+ (+monthly+,
  # +bimonthly+, +quarterly+, +semester+ or +yearly+) and +start_date+.
  #
  #   Conexa::Contract.create(
  #     plan_id: 5, customer_id: 127,
  #     payment_frequency: 'monthly', start_date: '2026-01-01'
  #   )
  #
  # === +due_day+ is conditionally required *and* conditionally forbidden
  #
  # Required on a customer's **first** contract (or when they use automatic
  # invoicing); **rejected** on every later one, which inherits the customer's
  # +defaultDueDay+:
  #
  #   422 CONTRACT_RECURRING_SALE_10
  #   "The due day can not be informed for customers who already have a contract"
  #
  # Code that always sends +due_day+ works at onboarding and fails forever after.
  # Read the code off the exception rather than the message:
  #
  #   rescue Conexa::ResponseError => e
  #     retry_without_due_day if e.api_error_codes.include?('CONTRACT_RECURRING_SALE_10')
  #   end
  #
  # === Creating, charging and settling in one call
  #
  # +generate_sales: 'firstOccurrenceSettleRetroactive'+ also generates *and
  # settles* retroactive charges, and then requires +expense_settlement+. It
  # replaces a three-call sequence in which each step can fail on its own.
  #
  #   Conexa::Contract.create(
  #     plan_id: 5, customer_id: 127,
  #     payment_frequency: 'monthly', start_date: '2026-01-01',
  #     generate_sales: 'firstOccurrenceSettleRetroactive',
  #     expense_settlement: { receiving_method_id: 53, account_id: 1 }
  #   )
  #
  # Other documented values: +firstOccurrence+ (default), +currentOccurrence+,
  # +nextOccurrence+.
  #
  # === Other documented fields
  #
  # +end_date+, +first_due_date+ (required when the customer uses automatic
  # invoicing), +fidelity_date+, +amount+, +discount_value+, +seller_id+,
  # +contract_summary+, +notes+, +membership_fee+, +nfse_description+,
  # +prorata_type+ (+startOfMonth+ / +notCalculate+ / +perDueDate+), +refund+
  # (an explicit +nil+ opts out even when the plan configures one),
  # +complementary_services+ (array), +extra_fields+ (array).
  #
  # +cost_center_id+ is *not* accepted on create — it 400s — even though it is
  # present when the contract is read back.
  #
  # @example End a contract
  #   Conexa::Contract.set_end_date(456, date: '2026-12-31')
  #
  # == Signature error codes (2026-12)
  #
  # Requesting a signature (+POST /contract/:id/signature/request+) can answer
  # +SIGNATURE_11+ (D4Sign initial authentication point differs from the
  # identity requirements in Conexa), +SIGNATURE_12+ (more than one identity
  # requirement enabled for the signer), +SIGNATURE_13+ (Conexa Sign: the
  # responsible person's data is incomplete) and +SIGNATURE_14+ (D4Sign requires a
  # type 2/3 digital certificate). All four are account configuration, not
  # something a retry fixes.
  #
  # == Attributes
  #
  # Checked against a live response, not only the collection — which omits
  # +isActive+, +extraFields+ and +firstDueDate+ from its `GET /contract/:id`
  # examples even though the API returns them.
  #
  # **There is no +status+ field on a contract.** +is_active+ is how you tell an
  # open contract from a closed one.
  #
  # @!attribute [r] contract_id
  #   @return [Integer] Contract ID (also accessible as #id)
  # @!attribute [r] customer_id
  #   @return [Integer] Customer ID
  # @!attribute [r] plan_id
  #   @return [Integer, nil] Plan ID
  # @!attribute [r] is_active
  #   @return [Boolean] whether the contract is open
  # @!attribute [r] start_date
  #   @return [String] Start date
  # @!attribute [r] end_date
  #   @return [String, nil] closing date. May be in the future on an **active**
  #     contract — a scheduled close is not a closed contract.
  # @!attribute [r] end_reason_id
  #   @return [Integer, nil] closing-reason id
  # @!attribute [r] due_day
  #   @return [Integer] day of the month the contract falls due
  # @!attribute [r] first_due_date
  #   @return [String, nil] due date of the first instalment
  # @!attribute [r] amount
  #   @return [Float] contract value
  # @!attribute [r] payment_frequency
  #   @return [String] monthly, bimonthly, quarterly, semester or yearly
  # @!attribute [r] date_sales_generation
  #   @return [String, nil] when sales are generated from the contract
  # @!attribute [r] cost_center_id
  #   @return [Integer, nil] cost centre — present on read, rejected on create
  # @!attribute [r] seller_id
  #   @return [Integer, nil] seller (user) id
  # @!attribute [r] contract_summary
  #   @return [String, nil] short description
  # @!attribute [r] fidelity_date
  #   @return [String, nil] loyalty date
  # @!attribute [r] had_prorata
  #   @return [Boolean] whether pro rata was applied
  #
  class Contract < Model
    primary_key_attribute :contract_id

    # Is this contract open?
    #
    # Reads +is_active+, which is what the API sends. It used to compare a
    # +status+ field that contracts have never had, so it answered +false+ for an
    # active contract — the answer that makes a caller create a second one.
    #
    # Deliberately not derived from +end_date+: an active contract can carry a
    # future closing date, so a present +end_date+ does not mean closed.
    #
    # **Prefer {#ended?} over `!active?`.** Ruby cannot tell +nil+ from +false+
    # through `!`, so `!active?` reads an *unknown* contract as closed — the
    # same "treat unknown as inactive" that this fix exists to remove. `ended?`
    # preserves the nil.
    #
    # @return [Boolean, nil] nil when the response did not carry +is_active+,
    #   rather than a guess
    def active?
      value = is_active
      value.nil? ? nil : !!value
    end

    # Is this contract closed?
    # @see #active?
    # @return [Boolean, nil] nil when the response did not carry +is_active+
    def ended?
      value = active?
      value.nil? ? nil : !value
    end

    # Set this contract's end date — closing it, or amending an existing closure.
    #
    # The endpoint is documented as "encerra um contrato ativo **ou atualiza a
    # data de encerramento**": it both closes and amends, and a future date on an
    # already-closed contract **reopens** it. `end_contract` is kept as an alias,
    # but the name understates what the call does.
    #
    # A contract cannot be closed retroactively past a day that already has
    # invoiced sales (422 CONTRACT_RECURRING_SALE_23).
    #
    # The API may answer with an empty body on success.
    #
    # @param params [Hash]
    # @option params [String] :date required, yyyy-MM-dd — the closing date
    # @option params [Integer] :reason_id closing-reason id, from
    #   Listagem de Contratos > Outros Cadastros > Motivo de Encerramento de Contrato
    # @option params [Boolean] :unlink_customer unlinks DDRs, mailboxes, extensions
    #   and recurring sales. Requires date <= today and no other active contracts;
    #   ends *all* the customer's recurring sales and cancels their uninvoiced sales.
    # @option params [String] :end_date deprecated alias for +:date+
    # @return [self]
    def set_end_date(params = {})
      params = self.class.normalize_end_params(params)
      Conexa::Request.patch(self.class.show_url(primary_key, "end"), params: params).call(class_name)
      self
    end
    alias_method :end_contract, :set_end_date

    # Ask the unit's active e-signature integration (Conexa Sign or D4Sign) to
    # send this contract out for signature.
    #
    # The API answers 204 with an empty body on success; there is no signature
    # id to read back. Not idempotent: a repeated call asks the provider to send
    # another request, so do not retry blindly after a timeout.
    #
    # Provider differences: +require_in_person_signature+ is D4Sign-only and
    # +cancel_pending_request_after_days+ is Conexa Sign-only; the other provider
    # accepts and ignores the field. Identity requirements left out follow the
    # unit's integration settings. +role+ and +delivery_method+ are
    # case-insensitive.
    #
    # Branch on the code, not the message (+e.api_error_codes+), on a 422:
    # SIGNATURE_01 no active integration, SIGNATURE_05 company signer not found
    # for +company_signers[].delivery_value+, SIGNATURE_06 provider failure (the
    # one that is reasonable to retry later), SIGNATURE_09 inactive contract,
    # SIGNATURE_13 Conexa Sign responsible-person data incomplete. SIGNATURE_02
    # to _04, _07, _08, _10 to _12 and _14 are D4Sign account or safe settings.
    #
    # @example
    #   contract.request_signature(
    #     contract_template_id: 1,
    #     company_signers:  [{ delivery_method: 'email', delivery_value: 'socio@empresa.com', role: 'sign' }],
    #     customer_signers: [{ delivery_method: 'whatsapp', delivery_value: '5511911223344',
    #                          role: 'sign', name: 'Maria Silva' }],
    #     cancel_pending_request_after_days: 7
    #   )
    #
    # @param params [Hash]
    # @option params [Integer] :contract_template_id required
    # @option params [String, nil] :contract_number substituted into the template
    # @option params [Array<Hash>] :company_signers required, each with
    #   +:delivery_method+ (+email+ or +whatsapp+), +:delivery_value+ (the
    #   partner's e-mail or phone, who must exist in the registry) and +:role+
    # @option params [Array<Hash>] :customer_signers required, each with
    #   +:delivery_method+, +:delivery_value+, +:role+ and +:name+
    # @option params [Boolean, nil] :require_photo
    # @option params [Boolean, nil] :require_photo_with_selfie
    # @option params [Boolean, nil] :require_digital_certificate present in the
    #   documented example body, absent from its parameter table
    # @option params [Boolean] :require_in_person_signature D4Sign only
    # @option params [Integer] :cancel_pending_request_after_days Conexa Sign
    #   only; minimum 0, and 0 turns automatic cancellation off for this request
    # @return [self]
    def request_signature(params = {})
      Conexa::Request.post(self.class.show_url(primary_key, "signature", "request"), params: params).call(class_name)
      self
    end

    class << self
      # Request a signature for a contract by ID
      # @see #request_signature
      # @param id [Integer, String] contract ID
      # @param params [Hash]
      # @return [Contract]
      def request_signature(id, params = {})
        find(id).request_signature(params)
      end

      # Set a contract's end date by ID
      # @see #set_end_date
      # @param id [Integer, String] contract ID
      # @return [Contract]
      def set_end_date(id, params = {})
        find(id).set_end_date(params)
      end
      alias_method :end_contract, :set_end_date

      # @deprecated Use {Conexa::Util.normalize_end_date_param}, which both "end"
      #   endpoints share.
      # @api private
      def normalize_end_params(params)
        Util.normalize_end_date_param(params)
      end

      # Create contract with custom product items
      # @param params [Hash] contract params including :items array
      # @return [Contract]
      def create_with_products(params = {})
        create(params)
      end
    end
  end
end
