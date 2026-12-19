# frozen_string_literal: true

module Conexa
  # Correspondence resource (Correspondência, Conexa Coworking). Read-only.
  #
  # @example Find a correspondence
  #   mail = Conexa::Correspondence.find(146)
  #   mail.status  # => "waitingPickup"
  #
  # @example List correspondences
  #   # Filters: id[], customer_id[], company_id[] (comma separated), status,
  #   # sender, tracking_code, shipping_method,
  #   # receipt_date_from / receipt_date_to, delivery_date_from / delivery_date_to
  #   # (yyyy-MM-dd)
  #   Conexa::Correspondence.all(status: 'waitingPickup', limit: 20)
  #
  # @!attribute [r] correspondence_id
  #   @return [Integer] Correspondence ID (also accessible as #id)
  # @!attribute [r] customer_id
  #   @return [Integer] Customer ID
  # @!attribute [r] company_id
  #   @return [Integer] Unit (company) ID
  # @!attribute [r] sender
  #   @return [String] Sender
  # @!attribute [r] emails
  #   @return [Array<String>, nil] E-mails
  # @!attribute [r] tracking_code
  #   @return [String, nil] Tracking code
  # @!attribute [r] status
  #   @return [String, nil] `waitingPickup`, `delivered`, `deliveredByEmail` or `forwarded`
  # @!attribute [r] receipt_date
  #   @return [String, nil] Receipt date/time
  # @!attribute [r] delivery_date
  #   @return [String, nil] Delivery date/time
  # @!attribute [r] delivered_to_emails
  #   @return [Array<String>, nil] E-mails the delivery was sent to
  # @!attribute [r] delivered_by
  #   @return [ConexaObject, nil] id, name of the responsible user
  # @!attribute [r] delivered_to_person
  #   @return [ConexaObject, nil] id, name of the linked person
  # @!attribute [r] notes
  #   @return [String, nil] Notes
  # @!attribute [r] shipping_method
  #   @return [String, nil] `motorcycleCourier`, `sedex`, `pac`, `mail` or `others`
  # @!attribute [r] attachment
  #   @return [String, nil] Attachment URL
  # @!attribute [r] mailboxes
  #   @return [Array<String>, nil] Customer mailboxes (depends on tenant configuration)
  # @!attribute [r] created_at
  #   @return [String, nil] Creation time
  # @!attribute [r] updated_at
  #   @return [String, nil] Last update time
  #
  class Correspondence < Model
    primary_key_attribute :correspondence_id

    READ_ONLY = "Correspondence é somente leitura: a API v2 só documenta " \
                "GET /correspondence/:id e GET /correspondences."

    %i[create save destroy].each do |name|
      define_method(name) { |*| raise RequestError, READ_ONLY }
    end
  end
end
