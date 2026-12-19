# frozen_string_literal: true

require "spec_helper"

RSpec.describe Conexa::ExtraField do
  let(:api_host) { "https://test.conexa.app" }
  let(:api_base) { "#{api_host}/index.php/api/v2" }
  let(:json) { { "Content-Type" => "application/json" } }
  let(:field) do
    { id: 124, name: "Filiação", type: "customer", showCustomerService: false,
      createdAt: "2026-06-08T21:26:56-03:00", updatedAt: nil }
  end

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
      expect(described_class.url).to eq("/extraFields")
      expect(described_class.show_url(124)).to eq("/extraField/124")
    end

    it "inherits from Model" do
      expect(described_class).to be < Conexa::Model
    end
  end

  describe ".create" do
    it "POSTs the body, then re-fetches by the returned id" do
      post = stub_request(:post, "#{api_base}/extraField")
             .with(body: { name: "Filiação", type: "customer", showCustomerService: false }.to_json)
             .to_return(status: 201, body: { id: 124 }.to_json, headers: json)
      get = stub_request(:get, "#{api_base}/extraField/124")
            .to_return(status: 200, body: field.to_json, headers: json)

      created = described_class.create(name: "Filiação", type: "customer", showCustomerService: false)

      expect(post).to have_been_requested
      expect(get).to have_been_requested
      expect(created.id).to eq(124)
      expect(created.created_at).to eq("2026-06-08T21:26:56-03:00")
    end
  end

  describe ".find" do
    it "reads GET /extraField/:id" do
      stub_request(:get, "#{api_base}/extraField/124").to_return(status: 200, body: field.to_json, headers: json)

      found = described_class.find(124)

      expect(found.id).to eq(124)
      expect(found.primary_key).to eq(124)
      expect(found.show_customer_service).to be false
    end
  end

  describe ".all" do
    it "lists GET /extraFields with filters" do
      stub = stub_request(:get, "#{api_base}/extraFields")
             .with(query: hash_including({ "type" => "contract", "name" => "Tipo", "limit" => "10", "offset" => "0" }))
             .to_return(
               status: 200,
               body: { data: [field], pagination: { limit: 10, offset: 0, hasNext: false } }.to_json,
               headers: json
             )

      result = described_class.all(type: "contract", name: "Tipo", limit: 10)

      expect(stub).to have_been_requested
      expect(result.data.first).to be_a(described_class)
      expect(result.data.first.id).to eq(124)
    end
  end

  describe "#save" do
    it "PATCHes only the changed attributes" do
      stub_request(:get, "#{api_base}/extraField/124").to_return(status: 200, body: field.to_json, headers: json)
      patch = stub_request(:patch, "#{api_base}/extraField/124")
              .with(body: { name: "Filiação do cliente" }.to_json)
              .to_return(status: 200, body: field.merge(name: "Filiação do cliente").to_json, headers: json)

      record = described_class.find(124)
      record.name = "Filiação do cliente"
      record.save

      expect(patch).to have_been_requested
      expect(record.name).to eq("Filiação do cliente")
    end
  end

  describe ".destroy" do
    it "DELETEs /extraField/:id and tolerates the 204 with no body" do
      stub = stub_request(:delete, "#{api_base}/extraField/124").to_return(status: 204, body: "")

      described_class.destroy(124)

      expect(stub).to have_been_requested
    end
  end
end
