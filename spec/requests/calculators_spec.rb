require "rails_helper"

RSpec.describe "Calculators", type: :request do
  describe "GET /new" do
    it "returns success and shows the form" do
      get new_calculator_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to match(/Numbers/i)
    end
  end

  describe "POST /calculate (HTML)" do
    it "renders the form with result for multiply" do
      post calculate_calculators_path, params: { numbers: "10,2,3", op: "multiply" }
      expect(response).to have_http_status(:ok)
      expect(response.body).to match(/Result:/i)
      expect(response.body).to match(/60(?:\.0)?/)
    end
  end

  describe "POST /calculate (JSON)" do
    it "returns JSON result for divide" do
      post calculate_calculators_path, params: { numbers: "10,5", op: "divide" }, as: :json
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["result"].to_f).to be_within(0.0001).of(2.0)
    end

    it "returns division by zero error" do
      post calculate_calculators_path, params: { numbers: "10,0", op: "divide" }, as: :json
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["result"].to_s.downcase).to include("division by zero")
    end
  end
end
