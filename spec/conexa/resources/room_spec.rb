# frozen_string_literal: true

require "spec_helper"

RSpec.describe Conexa::Room do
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
      expect(described_class.url).to eq("/rooms")
      expect(described_class.show_url(2591)).to eq("/room/2591")
    end

    it "inherits from Model" do
      expect(described_class).to be < Conexa::Model
    end
  end

  describe ".find" do
    it "reads GET /room/:id and exposes the primary key" do
      stub = stub_request(:get, "#{api_base}/room/2591")
             .to_return(status: 200, body: { roomId: 2591, companyId: 3, name: "HUE3", capacity: 10,
                                             isActive: true }.to_json, headers: json)

      record = described_class.find(2591)

      expect(stub).to have_been_requested
      expect(record).to be_a(described_class)
      expect(record.room_id).to eq(2591)
      expect(record.id).to eq(2591)
      expect(record.name).to eq("HUE3")
    end
  end

  describe ".all" do
    it "lists GET /rooms with the documented filters and pagination" do
      stub = stub_request(:get, "#{api_base}/rooms")
             .with(query: hash_including({ "companyId" => ["3,4"], "isActive" => "1", "limit" => "10",
                                           "offset" => "0" }))
             .to_return(
               status: 200,
               body: { data: [{ roomId: 2591, companyId: 3, name: "HUE3", capacity: 10, isActive: true }],
                       pagination: { limit: 10, offset: 0, hasNext: false } }.to_json,
               headers: json
             )

      result = described_class.all("company_id[]" => "3,4", is_active: 1, limit: 10)

      expect(stub).to have_been_requested
      expect(result).to be_a(Conexa::Result)
      expect(result.data.first).to be_a(described_class)
      expect(result.data.first.id).to eq(2591)
      expect(result.pagination.has_next).to be false
    end
  end

  describe "writes" do
    it "refuses create, save and destroy without touching the network" do
      expect { described_class.create({}) }.to raise_error(Conexa::RequestError, /somente leitura/)
      expect { described_class.new("room_id" => 2591).save }.to raise_error(Conexa::RequestError)
      expect { described_class.destroy(2591) }.to raise_error(Conexa::RequestError)
      expect(a_request(:any, /test\.conexa\.app/)).not_to have_been_made
    end
  end
end

RSpec.describe "Conexa::Room and Conexa::RoomBooking URLs" do
  it "do not collide" do
    expect(Conexa::Room.url).to eq("/rooms")
    expect(Conexa::RoomBooking.url).to eq("/room/bookings")
    expect(Conexa::Room.show_url(1)).to eq("/room/1")
    expect(Conexa::RoomBooking.show_url(1)).to eq("/room/booking/1")
  end
end
