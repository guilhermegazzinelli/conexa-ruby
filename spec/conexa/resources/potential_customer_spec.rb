# frozen_string_literal: true

require "spec_helper"

RSpec.describe Conexa::PotentialCustomer do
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

  it "inherits from Model" do
    expect(described_class).to be < Conexa::Model
  end

  describe ".create" do
    let(:params) do
      { companyId: 3, partnerId: 1, contactNames: "João da Silva", emails: ["joao@example.com"],
        interestServicesIds: [1, 2], receiveInformativeEmails: true }
    end

    it "POSTs /potentialCustomer and does not re-fetch" do
      post = stub_request(:post, "#{api_base}/potentialCustomer")
             .with(body: params.to_json)
             .to_return(status: 201, body: { id: 77 }.to_json, headers: json)

      lead = described_class.create(params)

      expect(post).to have_been_requested.once
      expect(a_request(:get, /test\.conexa\.app/)).not_to have_been_made
      expect(lead.id).to eq(77)
      expect(lead.contact_names).to eq("João da Silva")
    end

    it "returns the local object when the API answers with no body" do
      stub_request(:post, "#{api_base}/potentialCustomer").to_return(status: 201, body: "")

      lead = described_class.create(params)

      expect(lead.id).to be_nil
      expect(lead.company_id).to eq(3)
    end

    it "is refused in read-only mode before reaching the network" do
      stub = stub_request(:post, "#{api_base}/potentialCustomer")

      Conexa.read_only do
        expect { described_class.create(params) }.to raise_error(Conexa::ReadOnlyError)
      end
      expect(stub).not_to have_been_requested
    end
  end

  describe "reads and other writes" do
    it "raise a RequestError instead of calling an endpoint that does not exist" do
      expect { described_class.find(1) }.to raise_error(Conexa::RequestError, %r{POST /potentialCustomer})
      expect { described_class.all(limit: 10) }.to raise_error(Conexa::RequestError)
      expect { described_class.where(name: "x") }.to raise_error(Conexa::RequestError)
      expect { described_class.destroy(1) }.to raise_error(Conexa::RequestError)
      expect { described_class.new("id" => 1).save }.to raise_error(Conexa::RequestError)
      expect { described_class.new("id" => 1).fetch }.to raise_error(Conexa::RequestError)
      expect(a_request(:any, /test\.conexa\.app/)).not_to have_been_made
    end
  end
end
