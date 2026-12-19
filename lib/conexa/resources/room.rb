# frozen_string_literal: true

module Conexa
  # Room resource (Sala de Reunião, Conexa Coworking). Read-only.
  #
  # Bookings are a separate resource, {RoomBooking}, under `/room/booking`.
  # This one reads `/room/:id` and `/rooms`.
  #
  # @example Find a room
  #   room = Conexa::Room.find(2591)
  #   room.name      # => "HUE3"
  #   room.capacity  # => 10
  #
  # @example List rooms
  #   # Filters: id[] and company_id[] (comma separated), name (partial),
  #   # is_active, capacity, is_customer_bookable
  #   Conexa::Room.all('company_id[]' => '3,4', is_active: 1, limit: 50)
  #
  # @!attribute [r] room_id
  #   @return [Integer] Room ID (also accessible as #id)
  # @!attribute [r] company_id
  #   @return [Integer] Unit (company) ID
  # @!attribute [r] name
  #   @return [String, nil] Room name
  # @!attribute [r] description
  #   @return [String, nil] Description
  # @!attribute [r] image_url
  #   @return [String, nil] Public URL of the first image
  # @!attribute [r] capacity
  #   @return [Integer] Maximum people; 0 when not configured
  # @!attribute [r] amenities
  #   @return [Array<String>] Amenity names
  # @!attribute [r] is_private
  #   @return [Boolean] Whether the room is linked to a customer
  # @!attribute [r] customer_id
  #   @return [Integer, nil] Customer linked to a private room
  # @!attribute [r] is_customer_bookable
  #   @return [Boolean] Whether customers can book it in the Customer Area
  # @!attribute [r] is_active
  #   @return [Boolean] Whether the room is active
  # @!attribute [r] service_category_id
  #   @return [Integer] Service category ID
  # @!attribute [r] cost_center_id
  #   @return [Integer] Cost center ID
  # @!attribute [r] price
  #   @return [Numeric, nil] Hourly price
  # @!attribute [r] morning_price
  #   @return [ConexaObject] weekdays, saturday, sunday_and_holiday, start_time, end_time
  #     (afternoon_price, evening_price and daily_price have the same shape)
  # @!attribute [r] advanced_pricing
  #   @return [Array<ConexaObject>, nil] duration, pay_as_you_go_customer, contractual_customer
  # @!attribute [r] hourly_prices
  #   @return [ConexaObject, nil] weekdays, saturday, sunday and holiday intervals
  # @!attribute [r] operating_hours
  #   @return [ConexaObject] start_time, end_time (Monday to Friday)
  # @!attribute [r] address
  #   @return [ConexaObject, nil] Address of the room or of its unit
  # @!attribute [r] created_at
  #   @return [String, nil] Creation time (ISO 8601)
  # @!attribute [r] updated_at
  #   @return [String, nil] Last update time (ISO 8601)
  #
  class Room < Model
    primary_key_attribute :room_id

    READ_ONLY = "Room é somente leitura: a API v2 só documenta GET /room/:id e GET /rooms."

    %i[create save destroy].each do |name|
      define_method(name) { |*| raise RequestError, READ_ONLY }
    end

    class << self
      def url(*params)
        ["/rooms", *params].join "/"
      end

      def show_url(*params)
        ["/room", *params].join "/"
      end
    end
  end
end
