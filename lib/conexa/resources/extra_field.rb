# frozen_string_literal: true

module Conexa
  # ExtraField resource (Campo Extra)
  #
  # A custom field that can be attached to customers, plans or contracts. The
  # values themselves travel on those resources (`extraFields: [{id:, value:}]`);
  # this resource manages the field definitions.
  #
  # The API identifies a field by a plain `id`, not by an `extraFieldId`, so
  # #id, #primary_key and the create/save/destroy flow all use `id`.
  #
  # @example Create a field
  #   field = Conexa::ExtraField.create(name: 'Filiação', type: 'customer', show_customer_service: false)
  #   field.id  # => 124
  #
  # @example Find and update a field
  #   field = Conexa::ExtraField.find(124)
  #   field.name = 'Filiação do cliente'
  #   field.save
  #
  # @example List fields
  #   # Filters: id[] (comma separated), name (partial), type, show_customer_service
  #   Conexa::ExtraField.all(type: 'contract', limit: 50)
  #
  # @example Delete a field (permanent: removes every value stored under it)
  #   Conexa::ExtraField.destroy(124)
  #
  # @!attribute [r] id
  #   @return [Integer] Extra field ID
  # @!attribute [r] name
  #   @return [String] Field name (max 255 characters)
  # @!attribute [r] type
  #   @return [String] `customer`, `plan` or `contract`
  # @!attribute [r] show_customer_service
  #   @return [Boolean] Whether the field shows in the customer service info
  #     (only allowed when type is `customer`)
  # @!attribute [r] created_at
  #   @return [String] Creation time (W3C)
  # @!attribute [r] updated_at
  #   @return [String, nil] Last update time (W3C)
  #
  class ExtraField < Model
    primary_key_attribute :id

    # The documented key is `id`; Model's default would be "extra_field_id", which
    # create would then store as an unsaved attribute and send back on #save.
    def primary_key_name
      "id"
    end

    class << self
      def url(*params)
        ["/extraFields", *params].join "/"
      end

      def show_url(*params)
        ["/extraField", *params].join "/"
      end
    end
  end
end
