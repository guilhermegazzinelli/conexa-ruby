# frozen_string_literal: true

require "spec_helper"

# Asserts the gem against the published API contract, not against itself.
#
# The rest of the suite stubs HTTP with expectations written from the
# implementation, so it cannot see a wrong verb, a wrong URL or a wrong field
# name. This file compares what the gem emits against
# docs/api-v2-reference.md, Conexa's own documentation (extracted 2026-12-19).
#
# It is the CI form of the sweep that found `Conexa::Company.url == "/companys"`.
RSpec.describe "API v2 contract" do
  # Paths the gem uses that the collection does not document. The collection is
  # incomplete for several read endpoints, so absence here is not evidence of
  # breakage — listing them explicitly is what makes a *new* undocumented path
  # fail this spec instead of slipping through.
  #
  # A read-only probe of the production tenant on 2026-08-12 confirmed that
  # /accounts, /suppliers and /serviceCategories return real data, and that the
  # /creditCard reads do NOT exist (404). The 2026-08-13 collection refresh then
  # documented the first three, so they left this list — the probe was right and
  # the collection was merely behind. See .okf/architecture/resource-catalog.md.
  UNDOCUMENTED = [
    # Verified absent from the API, not just from the collection. Kept here so the
    # spec passes, but CreditCard reads are dead surface — see the catalogue.
    ["GET",  "/creditCard"],
    ["GET",  "/creditCard/:id"],
    ["POST", "/charge/cancel/:id"],
    ["POST", "/charge/sendEmail/:id"]
  ].freeze

  # Models the API only lets you create: the collection documents a POST and no
  # read or list endpoint, so the two "documented path" checks below do not
  # apply. Their POST is covered by the ACTIONS table instead. Add a model here
  # only when the documentation really has no GET for it, and say so.
  CREATE_ONLY = [
    Conexa::PotentialCustomer # POST /potentialCustomer
  ].freeze

  # Every endpoint a resource reaches with a hand-picked verb and path, i.e.
  # everything Model's CRUD does not derive. This table is the thing that has to
  # stay honest; the last example in this file proves nothing was added without
  # being listed here.
  ACTIONS = [
    # Overrides Model#create to skip the re-fetch: there is no read endpoint.
    { file: "credit_card.rb",        method: "CreditCard#create",                verb: "POST",  path: "/creditCard" },
    # Overrides Model#create to skip the re-fetch: there is no read endpoint.
    { file: "potential_customer.rb", method: "PotentialCustomer#create",         verb: "POST",  path: "/potentialCustomer" },
    { file: "charge.rb",             method: "Charge#settle",                    verb: "PATCH", path: "/charge/:id/settle" },
    { file: "charge.rb",             method: "Charge#pix",                       verb: "GET",   path: "/charge/:id/pix" },
    { file: "charge.rb",             method: "Charge#cancel",                    verb: "POST",  path: "/charge/cancel/:id" },
    { file: "charge.rb",             method: "Charge#send_email",                verb: "POST",  path: "/charge/sendEmail/:id" },
    { file: "contract.rb",           method: "Contract#end_contract",            verb: "PATCH", path: "/contract/:id/end" },
    { file: "recurring_sale.rb",     method: "RecurringSale#end_recurring_sale", verb: "PATCH", path: "/recurringSale/:id/end" },
    { file: "room_booking.rb",       method: "RoomBooking#cancel",               verb: "PATCH", path: "/room/booking/:id/cancel" },
    { file: "room_booking.rb",       method: "RoomBooking#checkout",             verb: "POST",  path: "/room/booking/:id/checkout" },
    { file: "room_booking.rb",       method: "RoomBooking.checkin",              verb: "POST",  path: "/checkin" },
    { file: "room_booking.rb",       method: "RoomBooking.standalone_checkout",  verb: "POST",  path: "/checkout" },
    { file: "contract.rb",           method: "Contract#request_signature",        verb: "POST",  path: "/contract/:id/signature/request" },
    { file: "bill.rb",               method: "Bill#settle",                       verb: "PATCH", path: "/bill/:id/settle" },
    { file: "account.rb",            method: "Account.movements",                 verb: "GET",   path: "/account/:id/movements" },
    { file: "room_booking.rb",       method: "RoomBooking.simulate",              verb: "POST",  path: "/room/booking/simulate" },
    { file: "charge.rb",             method: "Charge#pay_with_credit_card",       verb: "POST",  path: "/charge/:id/payWithCreditCard" }
  ].freeze

  def self.model_classes
    Conexa.constants
          .map { |c| Conexa.const_get(c) }
          .select { |c| c.is_a?(Class) && c < Conexa::Model }
          .sort_by(&:name)
  end

  def allowed?(verb, path)
    ApiReference.documented?(verb, path) || UNDOCUMENTED.include?([verb, path])
  end

  def explain(verb, path)
    others = ApiReference.methods_for(path)
    return "#{verb} #{path} is not documented and is not on the UNDOCUMENTED allowlist" if others.empty?

    "#{verb} #{path} is not documented — the collection documents #{others.join('/')} for that path"
  end

  describe "resource URLs" do
    (model_classes - CREATE_ONLY).each do |klass|
      context klass.name.split("::").last do
        it "lists at a documented path" do
          path = klass.url.to_s
          expect(allowed?("GET", path)).to be(true), -> { explain("GET", path) }
        end

        it "reads one at a documented path" do
          path = klass.show_url(":id").to_s
          expect(allowed?("GET", path)).to be(true), -> { explain("GET", path) }
        end
      end
    end
  end

  describe "create-only resources" do
    CREATE_ONLY.each do |klass|
      it "#{klass.name.split('::').last} creates at a documented path" do
        path = klass.show_url.to_s
        expect(allowed?("POST", path)).to be(true), -> { explain("POST", path) }
      end
    end
  end

  describe "action endpoints" do
    ACTIONS.each do |action|
      it "#{action[:method]} uses #{action[:verb]} #{action[:path]}" do
        expect(allowed?(action[:verb], action[:path]))
          .to be(true), -> { explain(action[:verb], action[:path]) }
      end
    end
  end

  # Without this, someone adds a new hand-written endpoint, forgets the ACTIONS
  # row, and the contract check silently stops covering it.
  it "has an ACTIONS row for every hand-written request in lib/conexa/resources" do
    found = Dir[File.expand_path("../../lib/conexa/resources/*.rb", __dir__)].flat_map do |path|
      File.readlines(path)
          .grep(/Conexa::Request\.(get|post|put|patch|delete)\b/)
          .map { |line| [File.basename(path), line[/Conexa::Request\.(\w+)/, 1].upcase] }
    end

    expect(found.tally).to eq(ACTIONS.map { |a| [a[:file], a[:verb]] }.tally)
  end
end
