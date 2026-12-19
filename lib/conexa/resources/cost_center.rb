# frozen_string_literal: true

module Conexa
  # CostCenter resource (Centro de Custo)
  #
  # @example Find a cost center
  #   center = Conexa::CostCenter.find(11)
  #   center.name  # => "Marketing"
  #
  # @example List cost centers
  #   centers = Conexa::CostCenter.all(limit: 50)
  #
  # @example Create a cost center (only +name+, up to 255 characters)
  #   Conexa::CostCenter.create(name: 'Marketing')
  #   # 422 COST_CENTER_01 when the name is already taken
  #
  # @!attribute [r] cost_center_id
  #   @return [Integer] Cost center ID (also accessible as #id)
  # @!attribute [r] name
  #   @return [String] Cost center name
  # @!attribute [r] created_at
  #   @return [String] Created at timestamp
  # @!attribute [r] updated_at
  #   @return [String] Updated at timestamp
  #
  # The documented response has no +is_active+ field (only +cost_center_id+,
  # +name+ and the timestamps); +GET /costCenters+ filters on +is_active+ though.
  #
  # == Error codes worth branching on
  #
  # * +COST_CENTER_01+ (422) there is already a cost center with this name
  #   (documented 2026-12)
  #
  class CostCenter < Model
    primary_key_attribute :cost_center_id

    class << self
      def url(*params)
        ["/costCenters", *params].join '/'
      end

      def show_url(*params)
        ["/costCenter", *params].join '/'
      end
    end
  end
end
