# frozen_string_literal: true

require "spec_helper"

RSpec.describe Conexa::RateLimitError do
  let(:base) { "https://test.conexa.app/index.php/api/v2" }
  let(:headers) do
    { "Content-Type" => "application/json", "X-Rate-Limit-Limit" => "60",
      "X-Rate-Limit-Remaining" => "0", "X-Rate-Limit-Reset" => "42" }
  end
  let(:body) { { message: "Rate limit exceeded!" }.to_json }

  def capture
    yield
    nil
  rescue Conexa::ResponseError => e
    e
  end

  context "on a GET with all headers" do
    subject(:error) do
      stub_request(:get, "#{base}/charge/1").to_return(status: 429, body: body, headers: headers)
      capture { Conexa::Request.get("/charge/1").run }
    end

    it { is_expected.to be_a(described_class) }
    it { is_expected.to be_a(Conexa::ResponseError) }
    it { expect(error.limit).to eq(60) }
    it { expect(error.remaining).to eq(0) }
    it { expect(error.retry_after).to eq(42) }
    it { expect(error.message).to include("Rate limit exceeded!") }
    it { expect(error.api_response).to eq("message" => "Rate limit exceeded!") }
    it { expect(error.api_errors).to eq([]) }

    it "does not retry" do
      error
      expect(a_request(:get, "#{base}/charge/1")).to have_been_made.once
    end
  end

  context "on a PATCH" do
    it "raises RateLimitError" do
      stub_request(:patch, "#{base}/charge/1/settle").to_return(status: 429, body: body, headers: headers)
      error = capture { Conexa::Request.patch("/charge/1/settle", params: { paid_at: "2026-01-01" }).run }
      expect(error).to be_a(described_class)
      expect(error.retry_after).to eq(42)
    end
  end

  context "with missing headers" do
    it "returns nil for each" do
      stub_request(:get, "#{base}/charge/1").to_return(status: 429, body: body)
      error = capture { Conexa::Request.get("/charge/1").run }
      expect([error.limit, error.remaining, error.retry_after]).to eq([nil, nil, nil])
    end
  end

  context "with non-numeric headers" do
    it "returns nil" do
      stub_request(:get, "#{base}/charge/1").to_return(
        status: 429, body: body, headers: { "X-Rate-Limit-Reset" => "soon", "X-Rate-Limit-Limit" => "" }
      )
      error = capture { Conexa::Request.get("/charge/1").run }
      expect([error.limit, error.retry_after]).to eq([nil, nil])
    end
  end

  context "with a non-JSON body" do
    it "still raises RateLimitError" do
      stub_request(:get, "#{base}/charge/1").to_return(status: 429, body: "<html>Too many</html>", headers: headers)
      error = capture { Conexa::Request.get("/charge/1").run }
      expect(error).to be_a(described_class)
      expect(error.api_response).to eq({})
      expect(error.retry_after).to eq(42)
    end
  end

  context "with an empty body" do
    it "still raises RateLimitError" do
      stub_request(:get, "#{base}/charge/1").to_return(status: 429, body: "")
      expect(capture { Conexa::Request.get("/charge/1").run }).to be_a(described_class)
    end
  end

  describe "header name forms" do
    it "reads symbolized and raw names" do
      response = double(headers: { x_rate_limit_reset: "7" })
      error = described_class.new({}, double(message: "x", response: response))
      expect(error.retry_after).to eq(7)
      response = double(headers: { "X-Rate-Limit-Limit" => "60" })
      error = described_class.new({}, double(message: "x", response: response))
      expect(error.limit).to eq(60)
    end
  end

  describe "other statuses" do
    {
      404 => Conexa::NotFound,
      422 => Conexa::ResponseError,
      500 => Conexa::ResponseError
    }.each do |status, klass|
      it "keeps #{status} as #{klass}" do
        stub_request(:get, "#{base}/charge/1").to_return(
          status: status, body: { message: "nope" }.to_json, headers: headers
        )
        error = capture { Conexa::Request.get("/charge/1").run }
        expect(error).to be_a(klass)
        expect(error).not_to be_a(described_class)
      end
    end
  end
end
