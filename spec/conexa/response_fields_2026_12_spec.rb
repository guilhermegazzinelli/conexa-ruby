# frozen_string_literal: true

require "spec_helper"

# The 2026-12 documentation renamed or replaced fields the gem documents and
# reads. Each reader below returns the new field and falls back to the old one,
# so code works whichever the API sends.
RSpec.describe "2026-12 response field changes" do
  describe Conexa::Product do
    it "reads serviceCategoryId" do
      expect(described_class.new("serviceCategoryId" => 7).service_category_id).to eq(7)
    end

    it "falls back to the old categoryId" do
      expect(described_class.new("categoryId" => 3).service_category_id).to eq(3)
    end

    it "prefers the new field when both are sent" do
      product = described_class.new("serviceCategoryId" => 7, "categoryId" => 3)

      expect(product.service_category_id).to eq(7)
    end

    it "answers category_id from the new field, with a one-time warning" do
      product = described_class.new("serviceCategoryId" => 7)

      expect { expect(product.category_id).to eq(7) }.to output(/service_category_id/).to_stderr
      expect { product.category_id }.not_to output.to_stderr
    end
  end

  describe Conexa::Person do
    it "reads isCompanyPartner" do
      expect(described_class.new("isCompanyPartner" => true).is_company_partner).to be(true)
    end

    it "falls back to the misspelled isCompanyPertner" do
      expect(described_class.new("isCompanyPertner" => true).is_company_partner).to be(true)
    end

    it "treats false under the new name as an answer, not as absent" do
      person = described_class.new("isCompanyPartner" => false, "isCompanyPertner" => true)

      expect(person.is_company_partner).to be(false)
    end

    it "is nil when neither is sent" do
      expect(described_class.new("name" => "x").is_company_partner).to be_nil
    end

    it "keeps the misspelled reader as a deprecated alias" do
      person = described_class.new("isCompanyPartner" => true)

      expect { expect(person.is_company_pertner).to be(true) }
        .to output(/is_company_partner/).to_stderr
    end
  end

  describe Conexa::Sale do
    it "derives product_id from the product object" do
      sale = described_class.new("saleId" => 1, "product" => { "id" => 2521, "name" => "Mensalidade" })

      expect(sale.product_id).to eq(2521)
      expect(sale.product.name).to eq("Mensalidade")
    end

    it "still reads a flat productId" do
      expect(described_class.new("productId" => 9).product_id).to eq(9)
    end

    it "is nil when the response carries neither" do
      expect(described_class.new("saleId" => 1).product_id).to be_nil
    end
  end

  describe Conexa::ServiceCategory do
    let(:benefit) { { "code" => "01", "type" => "percent", "value" => 5.0 } }

    it "falls back to municipal_benefit.code, with a warning" do
      category = described_class.new("municipalBenefit" => benefit)

      expect { expect(category.municipal_benefit_code).to eq("01") }
        .to output(/municipal_benefit/).to_stderr
    end

    it "returns the legacy field while the API still sends it" do
      category = described_class.new("municipalBenefitCode" => "99", "municipalBenefit" => benefit)

      expect { expect(category.municipal_benefit_code).to eq("99") }.to output.to_stderr
    end

    it "is nil without either, and with a null municipalBenefit" do
      category = described_class.new("municipalBenefit" => nil)

      expect { expect(category.municipal_benefit_code).to be_nil }.to output.to_stderr
    end

    it "exposes the new municipal_benefit object" do
      expect(described_class.new("municipalBenefit" => benefit).municipal_benefit.type).to eq("percent")
    end
  end

  describe Conexa::RoomBooking do
    it "derives room_id from place.id" do
      expect(described_class.new("bookingId" => 1, "place" => { "id" => 5, "name" => "Sala" }).room_id).to eq(5)
    end
  end

  describe Conexa::Charge do
    it "lists the billet statuses of the 2026-12 documentation" do
      expect(described_class::BILLET_STATUSES).to contain_exactly(
        "notGenerated", "processing", "issued", "failed", "paid",
        "overdue", "canceled", "expired", "protested"
      )
    end

    it "reaches the billet object" do
      charge = described_class.new("billet" => { "status" => "issued", "url" => "u", "digitableLine" => "123" })

      expect(charge.billet.status).to eq("issued")
      expect(charge.billet.digitable_line).to eq("123")
    end

    it "sends generate_billet and max_credit_card_installments camelized" do
      sent = capture_requests(body: %({"data":{"id":5}})) do
        described_class.create(sales_ids: [1], generate_billet: true, max_credit_card_installments: 3)
      end.first

      expect(sent_payload(sent)).to include("generateBillet" => true, "maxCreditCardInstallments" => 3)
    end
  end

  describe Conexa::Customer do
    def create_payload(address)
      sent = capture_requests(body: %({"data":{"id":5}})) do
        described_class.create(name: "Michael", company_id: 3, address: address)
      end
      sent_payload(sent.first)["address"]
    end

    it "translates a two-letter country to countryCode, with a warning" do
      address = nil
      expect { address = create_payload(country: "us", city: "Burbank") }.to output(/country_code/).to_stderr

      expect(address).to eq("countryCode" => "US", "city" => "Burbank")
    end

    it "leaves a country name alone: it cannot be mapped without guessing" do
      address = nil
      expect { address = create_payload(country: "United States") }.not_to output.to_stderr

      expect(address).to eq("country" => "United States")
    end

    it "does not override an explicit country_code" do
      address = create_payload(country: "US", country_code: "CA")

      expect(address).to eq("country" => "US", "countryCode" => "CA")
    end

    it "passes country_code through untouched" do
      expect(create_payload(country_code: "US")).to eq("countryCode" => "US")
    end

    it "does not rewrite updates, which the documentation still lists as address.country" do
      customer = described_class.new("customerId" => 5)
      customer.address = { "country" => "US" }
      sent = capture_request { customer.save }

      expect(sent_payload(sent)["address"]).to eq("country" => "US")
    end
  end

  # Same idea as status_predicates_spec: what the gem reads, or documents as
  # readable, has to be a field the 2026-12 documentation actually has.
  describe "the attributes the new readers depend on" do
    {
      "GET /product/:id" => %w[serviceCategoryId isDefaultProduct active],
      "GET /products" => %w[serviceCategoryId],
      "GET /sale/:id" => %w[product],
      "GET /sales" => %w[product],
      "GET /person/:id" => %w[isCompanyPartner],
      "GET /persons" => %w[isCompanyPartner],
      "GET /serviceCategory/:id" => %w[municipalBenefit],
      "GET /charge/:id" => %w[billet billetUrl billetDigitableLine paymentDate],
      "GET /charges" => %w[billet],
      "GET /customer/:id" => %w[origin],
      "GET /room/booking/:id" => %w[place visitors],
      "GET /account/:id" => %w[balance],
      "GET /billCategory/:id" => %w[subcategories]
    }.each do |operation, fields|
      it "#{operation} documents #{fields.join(", ")}" do
        method, path = operation.split(" ")

        expect(ApiReference.response_fields(method, path)).to include(*fields)
      end
    end

    it "POST /charge documents the new request fields" do
      text = File.read(ApiReference::PATH)
      section = text[%r{^### POST /charge\n.*?(?=^### )}m]

      expect(section).to include("| generateBillet |", "| maxCreditCardInstallments |")
    end

    it "no longer documents the fields the readers replaced" do
      expect(ApiReference.response_fields("GET", "/product/:id")).not_to include("categoryId")
      expect(ApiReference.response_fields("GET", "/sale/:id")).not_to include("productId")
      expect(ApiReference.response_fields("GET", "/person/:id")).not_to include("isCompanyPertner")
    end

    it "documents the same billet statuses the constant lists" do
      text = File.read(ApiReference::PATH)
      row = text[/^\| billet\.status \|.*$/]
      documented = row.split("Podendo ser:").last.split("|").first.split(",").map(&:strip)

      expect(Conexa::Charge::BILLET_STATUSES).to match_array(documented)
    end
  end
end
