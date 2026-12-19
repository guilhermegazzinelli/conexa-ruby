# frozen_string_literal: true

require "spec_helper"

# Behaviour removed in 0.3.0. These pin the failure a caller sees, so the
# removal is a clear error rather than a silent change.
RSpec.describe "removed in 0.3.0" do
  describe "Charge#cancel and Charge#send_email" do
    # POST /charge/cancel/:id and POST /charge/sendEmail/:id are not in the API.
    it "no longer defines the instance methods" do
      charge = Conexa::Charge.new("charge_id" => 1)

      expect(charge).not_to respond_to(:cancel)
      expect(charge).not_to respond_to(:send_email)
    end

    it "no longer defines the class methods" do
      expect(Conexa::Charge).not_to respond_to(:cancel)
      expect(Conexa::Charge).not_to respond_to(:send_email)
    end

    it "still defines the documented actions" do
      expect(Conexa::Charge.new).to respond_to(:settle, :pix)
    end
  end

  describe "legacy page/size pagination" do
    it "raises a ParamError that points to limit/offset" do
      expect { Conexa::Contract.all(page: 2, size: 5) }
        .to raise_error(Conexa::ParamError, /limit: size, offset: \(page - 1\) \* size/)
    end

    it "keeps limit/offset working" do
      sent = capture_requests(body: { data: [], pagination: { hasNext: false } }.to_json) do
        Conexa::Contract.all(limit: 5, offset: 10)
      end.last

      expect(URI.decode_www_form(sent.uri.query).to_h).to include("limit" => "5", "offset" => "10")
    end
  end
end
