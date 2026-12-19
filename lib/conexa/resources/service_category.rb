# frozen_string_literal: true

module Conexa
  # ServiceCategory resource (Categoria de Serviço)
  #
  # @example Find a service category
  #   category = Conexa::ServiceCategory.find(1)
  #   category.name  # => "Consultoria"
  #
  # @example List service categories
  #   categories = Conexa::ServiceCategory.all(limit: 50)
  #
  # @!attribute [r] service_category_id
  #   @return [Integer] Service category ID (also accessible as #id)
  # @!attribute [r] name
  #   @return [String] Category name
  # @!attribute [r] is_active
  #   @return [Boolean] Whether the category is active
  # @!attribute [r] description
  #   @return [String, nil] Category description
  # @!attribute [r] municipal_benefit
  #   @return [ConexaObject, nil] Municipal benefit of the Portal Nacional (NFSe
  #     Nacional): +code+, +type+ (+none+, +fixed+ or +percent+) and +value+
  #     (2026-12). Replaces +municipal_benefit_code+.
  #
  class ServiceCategory < Model
    primary_key_attribute :service_category_id

    # @deprecated The 2026-12 documentation struck +municipalBenefitCode+ through
    #   in favor of +municipalBenefit+ (+code+, +type+, +value+). Use
    #   +municipal_benefit&.code+.
    #
    # Returns the legacy field when the API still sends it, otherwise the code
    # inside +municipal_benefit+.
    # @return [String, nil]
    def municipal_benefit_code
      self.class.deprecate(:municipal_benefit_code,
                           "`ServiceCategory#municipal_benefit_code` foi descontinuado na " \
                           "documentação da API v2 de 2026-12 em favor de `municipal_benefit` " \
                           "(code, type, value). Use `municipal_benefit&.code`. O método será " \
                           "removido em conexa 0.4.0.")
      legacy = @attributes['municipal_benefit_code']
      return legacy unless legacy.nil?

      benefit = @attributes['municipal_benefit']
      benefit.respond_to?(:code) ? benefit.code : nil
    end

    class << self
      def url(*params)
        ["/serviceCategories", *params].join '/'
      end

      def show_url(*params)
        ["/serviceCategory", *params].join '/'
      end
    end
  end
end
