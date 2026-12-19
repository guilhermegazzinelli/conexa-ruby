# frozen_string_literal: true

module Conexa
  # Bill (conta a pagar).
  #
  # == Error codes worth branching on (2026-12)
  #
  # * +BILL_03+ the payment could not be registered
  # * +BILL_04+ only an open bill can be settled
  # * +BILL_05+ installments exceed the payment method's maximum
  # * +BILL_06+ the installments' sum differs from the bill amount
  # * +BILL_07+ the cost centers could not be assigned
  # * +BILL_08+ amount or account of an already paid bill cannot change
  #
  # +BILL_01+ and +BILL_02+ (one cost center only; percentages must sum to 100)
  # predate this.
  class Bill  < Model
    def save
      raise NoMethodError, "Bill does not support save"
    end
  end
end
