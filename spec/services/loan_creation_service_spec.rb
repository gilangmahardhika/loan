require 'rails_helper'

RSpec.describe LoanCreationService do
  describe "#create_loan" do
    let(:user) { create(:user) }

    it "creates a loan" do
      params = {
        user_id: user.id,
        mrp: 10000000,
        dp: 5000000,
        police_number: "AB 1234 CD",
        machine_number: "1234567890"
      }
      loan = described_class.new(params).create_loan
      expect(loan).to be_a(Loan)
      expect(loan.mrp).to eq(10000000)
      expect(loan.dp).to eq(5000000)
      expect(loan.police_number).to eq("AB 1234 CD")
      expect(loan.machine_number).to eq("1234567890")
    end

    context "when loan creation fails" do
      it "raises an error" do
        params = {
          user_id: user.id,
          mrp: nil,
          dp: 5000000,
          police_number: "AB 1234 CD",
          machine_number: "1234567890"
        }
        expect {
          described_class.new(params).create_loan
        }.to raise_error(LoanCreationService::LoanCreationError, "Mrp can't be blank")
      end
    end
  end
end
