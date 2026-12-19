# frozen_string_literal: true

module Conexa
  # Potential customer (Cliente Potencial / Negociação do CRM).
  #
  # **Write-only.** API v2 documents `POST /potentialCustomer` and nothing else,
  # so there is nothing to re-fetch after a create and no way to list or read.
  # Reads raise {RequestError} instead of a 404 that reads as "no such record".
  # `#save` and `#destroy` are undocumented and not offered.
  #
  # @example Register a potential customer
  #   lead = Conexa::PotentialCustomer.create(
  #     company_id: 3, partner_id: 1, contact_names: 'João da Silva',
  #     name: 'Lorem Ipsum Ltda', phones: ['75988776655'],
  #     emails: ['joao@example.com'], interest_services_ids: [1, 2]
  #   )
  #   lead.id  # => the id the API answered with
  #
  # @!attribute [r] id
  #   @return [Integer] Potential customer ID, set from the create response
  #
  class PotentialCustomer < Model
    primary_key_attribute :id

    NO_READ = "a API v2 só documenta POST /potentialCustomer: não há endpoint " \
              "de leitura, listagem, atualização ou exclusão de cliente potencial."

    def primary_key_name
      "id"
    end

    # Model#create re-fetches the record; there is no read endpoint, so the id
    # from the response is all there is.
    # @return [self]
    def create
      created = Conexa::Request.post(self.class.show_url, params: to_hash).call(class_name)
      set_primary_key created.attributes["id"] if created.respond_to?(:attributes)
      self
    end

    %i[save fetch destroy].each do |name|
      define_method(name) { |*| raise RequestError, NO_READ }
    end

    class << self
      def url(*params)
        ["/potentialCustomer", *params].join "/"
      end

      def show_url(*params)
        ["/potentialCustomer", *params].join "/"
      end

      %i[all where find find_by find_by_hash find_by_id destroy].each do |name|
        define_method(name) { |*, **| raise RequestError, NO_READ }
      end
    end
  end
end
