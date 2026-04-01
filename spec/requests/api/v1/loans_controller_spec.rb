require 'rails_helper'

RSpec.describe "Api::V1::Loans", type: :request do
  describe "POST /loans" do
    let(:user) { create(:user) }
    let(:valid_params) do
      {
        user_id: user.id,
        mrp: "10000000",
        dp: "2000000",
        police_number: "B1234XYZ",
        machine_number: "MCH123456"
      }
    end

    context "with valid parameters" do
      it "creates a new loan and returns status created" do
        expect {
          post "/api/v1/loans", params: valid_params
        }.to change(Loan, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "returns the loan data in response" do
        post "/api/v1/loans", params: valid_params

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response).to have_key("user_id")
        expect(json_response).to have_key("loans")
      end
    end

    context "with invalid parameters" do
      it "returns unprocessable_entity when dp is greater than mrp" do
        invalid_params = valid_params.merge(dp: "15000000")

        post "/api/v1/loans", params: invalid_params

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_creation_error")
      end

      it "returns unprocessable_entity when required fields are missing" do
        post "/api/v1/loans", params: { user_id: user.id, mrp: "10000000" }

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_creation_error")
      end

      it "returns unprocessable_entity when police_number is duplicate" do
        create(:loan, police_number: "B1234XYZ")

        post "/api/v1/loans", params: valid_params

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_creation_error")
      end
    end

    context "when user does not exist" do
      it "returns not_found" do
        params_with_invalid_user = valid_params.merge(user_id: 999999)

        post "/api/v1/loans", params: params_with_invalid_user

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("user_not_found")
      end
    end
  end

  describe "POST /loans/approve" do
    let(:user) { create(:user) }
    let!(:loan) { create(:loan, user: user, status: :pending) }

    context "when loan exists and is pending" do
      it "approves the loan" do
        post "/api/v1/loans/approve", params: { user_id: user.id, police_number: loan.police_number }

        expect(response).to have_http_status(:ok)
        expect(loan.reload.status).to eq("approved")
      end
    end

    context "when loan does not exist" do
      it "returns not_found" do
        post "/api/v1/loans/approve", params: { user_id: 999999, police_number: "NONEXISTENT" }

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_not_found")
      end
    end

    context "when loan is already approved" do
      let!(:approved_loan) { create(:loan, user: user, status: :approved) }

      it "returns unprocessable_entity" do
        post "/api/v1/loans/approve", params: { user_id: user.id, police_number: approved_loan.police_number }

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_already_approved")
      end
    end
  end

  describe "POST /loans/reject" do
    let(:user) { create(:user) }
    let!(:loan) { create(:loan, user: user, status: :pending) }

    context "when loan exists and is pending" do
      it "rejects the loan" do
        post "/api/v1/loans/reject", params: { user_id: user.id, police_number: loan.police_number }

        expect(response).to have_http_status(:ok)
        expect(loan.reload.status).to eq("rejected")
      end
    end

    context "when loan does not exist" do
      it "returns not_found" do
        post "/api/v1/loans/reject", params: { user_id: 999999, police_number: "NONEXISTENT" }

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_not_found")
      end
    end

    context "when loan is already approved" do
      let!(:approved_loan) { create(:loan, user: user, status: :approved) }

      it "returns unprocessable_entity" do
        post "/api/v1/loans/reject", params: { user_id: user.id, police_number: approved_loan.police_number }

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_already_approved")
      end
    end

    context "when loan is already rejected" do
      let!(:rejected_loan) { create(:loan, user: user, status: :rejected) }

      it "returns unprocessable_entity" do
        post "/api/v1/loans/reject", params: { user_id: user.id, police_number: rejected_loan.police_number }

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to eq("loan_already_rejected")
      end
    end
  end
end
