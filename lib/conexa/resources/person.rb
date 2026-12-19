# frozen_string_literal: true

module Conexa
  # Person resource (Pessoa / Solicitante)
  #
  # @!attribute [r] person_id
  #   @return [Integer] Person ID
  # @!attribute [r] customer_id
  #   @return [Integer] Customer ID
  # @!attribute [r] is_guarantor
  #   @return [Boolean] Whether the person is a guarantor
  # @!attribute [r] cell_number
  #   @return [String, nil] Mobile number. +GET /persons+ and +GET /customers+
  #     accept a +cell_number+ filter (partial match) as of 2026-12.
  #
  class Person < Model
    # Is this person a partner of the customer company?
    #
    # The API spelled the field +isCompanyPertner+ until the 2026-12
    # documentation, which corrected it to +isCompanyPartner+. This reads the new
    # name and falls back to the misspelled one, so it works whichever the API
    # sends. Presence decides, not truthiness: +false+ is an answer.
    # @return [Boolean, nil]
    def is_company_partner # rubocop:disable Naming/PredicatePrefix -- the API field name
      return @attributes["is_company_partner"] if @attributes.key?("is_company_partner")

      @attributes["is_company_pertner"]
    end

    # @deprecated Misspelled; use {#is_company_partner}.
    # @return [Boolean, nil]
    def is_company_pertner # rubocop:disable Naming/PredicatePrefix -- the API field name
      self.class.deprecate(:is_company_pertner,
                           "`Person#is_company_pertner` tinha um erro de grafia na API; a " \
                           "documentação de 2026-12 o corrigiu para `isCompanyPartner`. Use " \
                           "`is_company_partner`. O alias será removido em conexa 0.4.0.")
      is_company_partner
    end
  end
end
