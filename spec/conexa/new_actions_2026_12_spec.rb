# frozen_string_literal: true

require "spec_helper"

# Verb, URL and JSON body on the wire for the 2026-12 additions to existing
# resources, captured rather than stubbed (see spec/support/request_capture.rb).
RSpec.describe "2026-12 actions on existing resources" do
  describe Conexa::Contract do
    let(:params) do
      { contract_template_id: 1,
        company_signers: [{ delivery_method: "email", delivery_value: "a@b.c", role: "sign" }],
        customer_signers: [{ delivery_method: "whatsapp", delivery_value: "5511911223344",
                             role: "sign", name: "Maria" }],
        require_in_person_signature: false,
        cancel_pending_request_after_days: 7 }
    end

    it "requests a signature with POST /contract/:id/signature/request, camelizing nested arrays" do
      sent = capture_request { described_class.request_signature(1153, params) }

      expect(sent.method).to eq(:post)
      expect(sent.uri.to_s).to end_with("/contract/1153/signature/request")
      expect(sent_payload(sent)).to eq(
        "contractTemplateId" => 1,
        "companySigners" => [{ "deliveryMethod" => "email", "deliveryValue" => "a@b.c", "role" => "sign" }],
        "customerSigners" => [{ "deliveryMethod" => "whatsapp", "deliveryValue" => "5511911223344",
                                "role" => "sign", "name" => "Maria" }],
        "requireInPersonSignature" => false,
        "cancelPendingRequestAfterDays" => 7
      )
    end

    it "returns the contract on an empty-body 204" do
      stub_request(:post, %r{signature/request}).to_return(status: 204, body: "")
      contract = described_class.new("contractId" => 9)

      expect(contract.request_signature(params)).to equal(contract)
    end

    it "exposes SIGNATURE_xx codes" do
      stub_request(:post, %r{signature/request}).to_return(
        status: 422, headers: { "Content-Type" => "application/json" },
        body: { message: "It was not possible to process your request",
                errors: [{ code: "SIGNATURE_09", message: "inactive" }] }.to_json
      )

      expect { described_class.new("contractId" => 9).request_signature(params) }
        .to raise_error(Conexa::ResponseError) { |e| expect(e.api_error_codes).to eq(["SIGNATURE_09"]) }
    end
  end

  describe Conexa::Bill do
    it "saves changes with PATCH /bill/:id sending only what changed" do
      bill = described_class.new("billId" => 1337, "amount" => 10)
      bill.amount = 149.99
      bill.cost_centers = [{ id: 1, percentage: 100 }]

      sent = capture_request { bill.save }

      expect(sent.method).to eq(:patch)
      expect(sent.uri.to_s).to end_with("/bill/1337")
      expect(sent_payload(sent)).to eq("amount" => 149.99, "costCenters" => [{ "id" => 1, "percentage" => 100 }])
    end

    it "settles with PATCH /bill/:id/settle and camelizes the body" do
      sent = capture_request(body: '{"remainderBillId":1356}') do
        described_class.new("billId" => 1232).settle(
          settlement_date: "2026-09-15", payment_method: { id: 35, installments_quantity: 4 },
          paid_amount: 49.99, is_partial: true, update_amount_on_excess: false
        )
      end

      expect(sent.method).to eq(:patch)
      expect(sent.uri.to_s).to end_with("/bill/1232/settle")
      expect(sent_payload(sent)).to eq(
        "settlementDate" => "2026-09-15",
        "paymentMethod" => { "id" => 35, "installmentsQuantity" => 4 },
        "paidAmount" => 49.99, "isPartial" => true, "updateAmountOnExcess" => false
      )
    end

    it "returns the remainder bill id" do
      stub_request(:get, %r{/bill/1232}).to_return(body: '{"billId":1232}')
      stub_request(:patch, %r{/bill/1232/settle}).to_return(body: '{"remainderBillId":1356}')

      expect(described_class.settle(1232, settlement_date: "2026-09-15").remainder_bill_id).to eq(1356)
    end

    it "copes with an empty-body answer" do
      stub_request(:patch, %r{/bill/5/settle}).to_return(status: 204, body: "")

      expect(described_class.new("billId" => 5).settle(settlement_date: "2026-09-15").remainder_bill_id).to be_nil
    end
  end

  describe Conexa::CostCenter do
    it "creates with POST /costCenter and reads the record back" do
      sent = capture_requests(body: '{"id":12,"costCenterId":12,"name":"CC"}') { described_class.create(name: "CC") }

      expect(sent.first.method).to eq(:post)
      expect(sent.first.uri.to_s).to end_with("/costCenter")
      expect(sent_payload(sent.first)).to eq("name" => "CC")
      expect(sent.last.method).to eq(:get)
    end
  end

  describe Conexa::Account do
    let(:page) do
      { data: [{ type: "transfer", direction: "out", amount: -100, reconciled: false }],
        pagination: { limit: 1, offset: 0, hasNext: true } }.to_json
    end

    it "lists movements with GET /account/:id/movements and camelized filters" do
      sent = capture_request(body: page) do
        described_class.movements(29, movement_date_from: "2026-09-26", direction: "in", limit: 20, offset: 0)
      end

      expect(sent.method).to eq(:get)
      expect(sent.uri.path).to end_with("/account/29/movements")
      expect(sent.headers).to include("Content-Type")
      expect(WebMock::Util::QueryMapper.query_to_values(sent.uri.query))
        .to eq("movementDateFrom" => "2026-09-26", "direction" => "in", "limit" => "20", "offset" => "0")
    end

    it "returns a paginated Result whose next_page stays on the movements endpoint" do
      urls = []
      stub_request(:get, /\.conexa\.app/).with { |r| urls << r.uri.to_s }.to_return(body: page)

      result = described_class.movements(29, limit: 1)

      expect(result).to be_a(Conexa::Result)
      expect(result.data.first.direction).to eq("out")
      expect(result.has_next?).to be(true)

      result.next_page
      expect(urls.last).to include("/account/29/movements")
      expect(urls.last).to include("offset=1")
    end

    it "defaults to limit 100 / offset 0" do
      sent = capture_request(body: page) { described_class.movements(29) }

      expect(WebMock::Util::QueryMapper.query_to_values(sent.uri.query)).to include("limit" => "100", "offset" => "0")
    end

    it "wraps an empty body in an empty Result" do
      stub_request(:get, /movements/).to_return(status: 200, body: "")

      expect(described_class.movements(29)).to be_empty
    end

    it "rejects a blank id" do
      expect { described_class.movements(" ") }.to raise_error(Conexa::RequestError)
    end
  end

  describe Conexa::RoomBooking do
    it "simulates with POST /room/booking/simulate" do
      body = '{"value":127.4,"originalValue":130,"discounts":[{"type":"CONTRACT","value":2.6}]}'
      sent = capture_request(body: body) do
        @result = described_class.simulate(customer_id: 1, room_id: 2, date: "2026-12-04",
                                           start_time: "08:00", final_time: "10:00")
      end

      expect(sent.method).to eq(:post)
      expect(sent.uri.to_s).to end_with("/room/booking/simulate")
      expect(sent_payload(sent)).to eq("customerId" => 1, "roomId" => 2, "date" => "2026-12-04",
                                       "startTime" => "08:00", "finalTime" => "10:00")
      expect(@result.original_value).to eq(130)
      expect(@result.discounts.first.type).to eq("CONTRACT")
    end

    it "is blocked in read-only mode, before any request" do
      stub = stub_request(:any, /\.conexa\.app/)

      Conexa.read_only do
        expect { described_class.simulate(room_id: 2) }.to raise_error(Conexa::ReadOnlyError)
      end
      expect(stub).not_to have_been_requested
    end
  end

  describe Conexa::Charge do
    let(:card) do
      { number: "4111111111111111", expiration_date: "12/30", cvc: "012", name: "JOAO",
        installments_quantity: 3, save_card: true, enable_recurring: true }
    end

    before { Conexa::Deprecation.reset! }

    it "pays with POST /charge/:id/payWithCreditCard" do
      sent = capture_request do
        expect { described_class.pay_with_credit_card(300_690, card) }.to output(/EXPERIMENTAL/).to_stderr
      end

      expect(sent.method).to eq(:post)
      expect(sent.uri.to_s).to end_with("/charge/300690/payWithCreditCard")
      expect(sent_payload(sent)).to eq("number" => "4111111111111111", "expirationDate" => "12/30",
                                       "cvc" => "012", "name" => "JOAO", "installmentsQuantity" => 3,
                                       "saveCard" => true, "enableRecurring" => true)
    end

    it "warns once per process" do
      stub_request(:post, /payWithCreditCard/).to_return(status: 204, body: "")
      charge = described_class.new("chargeId" => 1)

      expect { 2.times { charge.pay_with_credit_card(card) } }
        .to output(/\A(?:(?!EXPERIMENTAL).)*EXPERIMENTAL(?:(?!EXPERIMENTAL).)*\z/m).to_stderr
    end

    it "keeps card data out of the raised error and its warning" do
      stub_request(:post, /payWithCreditCard/).to_return(
        status: 422, headers: { "Content-Type" => "application/json" },
        body: { message: "It was not possible to process your request",
                errors: [{ code: "CREDIT_CARD_17", message: "limit" }] }.to_json
      )

      error = nil
      expect do
        described_class.new("chargeId" => 1).pay_with_credit_card(card)
      rescue Conexa::ResponseError => e
        error = e
      end.to output(satisfy { |s| !s.include?("4111") }).to_stderr

      expect(error.api_error_codes).to eq(["CREDIT_CARD_17"])
      expect(error.request_params.to_s).not_to include("4111")
      expect(error.message).not_to include("4111")

      # The RestClient exception keeps its request, and the request keeps the
      # payload twice: in args and encoded.
      request = error.error.response.request
      expect(request.args.inspect).not_to include("4111")
      expect(request.payload.to_s).not_to include("4111")
      expect(error.error.http_code).to eq(422)
    end
  end
end
