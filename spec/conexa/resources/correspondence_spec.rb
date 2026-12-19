# frozen_string_literal: true

require "spec_helper"

RSpec.describe Conexa::Correspondence do
  let(:api_host) { "https://test.conexa.app" }
  let(:api_base) { "#{api_host}/index.php/api/v2" }
  let(:json) { { "Content-Type" => "application/json" } }

  around(:each) do |example|
    VCR.turned_off do
      WebMock.enable!
      example.run
    end
  end

  before(:each) do
    Conexa.configure do |c|
      c.api_token = "test_token"
      c.api_host = api_host
    end
  end

  describe "class methods" do
    it "uses the documented paths" do
      expect(described_class.url).to eq("/correspondences")
      expect(described_class.show_url(146)).to eq("/correspondence/146")
    end

    it "inherits from Model" do
      expect(described_class).to be < Conexa::Model
    end
  end

  describe ".find" do
    it "reads GET /correspondence/:id and exposes the primary key" do
      stub = stub_request(:get, "#{api_base}/correspondence/146")
             .to_return(status: 200, body: { correspondenceId: 146, customerId: 541, sender: "Correios",
                                             status: "waitingPickup" }.to_json, headers: json)

      record = described_class.find(146)

      expect(stub).to have_been_requested
      expect(record).to be_a(described_class)
      expect(record.correspondence_id).to eq(146)
      expect(record.id).to eq(146)
      expect(record.status).to eq("waitingPickup")
    end
  end

  describe ".all" do
    it "lists GET /correspondences with the documented filters and pagination" do
      stub = stub_request(:get, "#{api_base}/correspondences")
             .with(query: hash_including({ "status" => "waitingPickup", "receiptDateFrom" => "2026-11-01",
                                           "limit" => "10", "offset" => "0" }))
             .to_return(
               status: 200,
               body: { data: [{ correspondenceId: 146, customerId: 541, sender: "Correios", status: "waitingPickup" }],
                       pagination: { limit: 10, offset: 0, hasNext: false } }.to_json,
               headers: json
             )

      result = described_class.all(status: "waitingPickup", receipt_date_from: "2026-11-01", limit: 10)

      expect(stub).to have_been_requested
      expect(result).to be_a(Conexa::Result)
      expect(result.data.first).to be_a(described_class)
      expect(result.data.first.id).to eq(146)
      expect(result.pagination.has_next).to be false
    end
  end

  describe "writes" do
    it "refuses create, save and destroy without touching the network" do
      expect { described_class.create({}) }.to raise_error(Conexa::RequestError, /somente leitura/)
      expect { described_class.new("correspondence_id" => 146).save }.to raise_error(Conexa::RequestError)
      expect { described_class.destroy(146) }.to raise_error(Conexa::RequestError)
      expect(a_request(:any, /test\.conexa\.app/)).not_to have_been_made
    end
  end
end
