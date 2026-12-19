# frozen_string_literal: true

module Conexa
  # CustomerService resource (Atendimento a cliente, Conexa Coworking). Read-only.
  #
  # @example Find a customer service
  #   service = Conexa::CustomerService.find(283)
  #   service.type  # => "faceToFaceVisit"
  #
  # @example List customer services
  #   # Filters: id[], user_id[], customer_id[], company_id[] (comma separated),
  #   # service_type, status_id, status, requester,
  #   # created_at_from / created_at_to (W3C: 2026-11-12T00:00:00-03:00)
  #   Conexa::CustomerService.all('customer_id[]' => '216,450', service_type: 'phoneCall', limit: 50)
  #
  # @!attribute [r] customer_service_id
  #   @return [Integer] Customer service ID (also accessible as #id)
  # @!attribute [r] type
  #   @return [String, nil] e.g. `phoneCall`, `faceToFaceVisit`
  # @!attribute [r] requester
  #   @return [ConexaObject] name, phones, email, company
  # @!attribute [r] emails
  #   @return [Array<String>, nil] Recipient e-mails
  # @!attribute [r] cell_number
  #   @return [Array<String>, nil] Recipient cell phones
  # @!attribute [r] notes
  #   @return [Array<ConexaObject>, nil] content, created_at
  # @!attribute [r] user_id
  #   @return [Integer] Responsible user ID
  # @!attribute [r] customer_id
  #   @return [Integer] Customer ID
  # @!attribute [r] company_id
  #   @return [Integer] Unit (company) ID
  # @!attribute [r] message_text
  #   @return [String, nil] Service text
  # @!attribute [r] sent_email
  #   @return [String, nil] `yes`, `no`, `pending` or nil
  # @!attribute [r] has_read
  #   @return [Boolean] Whether the service was read
  # @!attribute [r] attachment
  #   @return [String, nil] Attachment link
  # @!attribute [r] status
  #   @return [ConexaObject, nil] id, name (depends on tenant configuration)
  # @!attribute [r] created_at
  #   @return [String, nil] Creation time (W3C)
  # @!attribute [r] updated_at
  #   @return [String, nil] Last update time (W3C)
  #
  class CustomerService < Model
    primary_key_attribute :customer_service_id

    READ_ONLY = "CustomerService é somente leitura: a API v2 só documenta " \
                "GET /customerService/:id e GET /customerServices."

    %i[create save destroy].each do |name|
      define_method(name) { |*| raise RequestError, READ_ONLY }
    end
  end
end
