require 'rails_helper'

RSpec.describe LoanApprovalService do
  describe "#approve" do
    let(:loan) { create(:loan) }

    it "approves the loan" do
      service = described_class.new(loan)
      service.approve
      expect(loan.reload.status).to eq("approved")
    end

    it "returns the loan on success" do
      service = described_class.new(loan)
      result = service.approve
      expect(result).to eq(loan)
    end

    context "when loan is already approved" do
      let(:loan) { create(:loan, :approved) }

      it "raises LoanAlreadyApprovedError" do
        service = described_class.new(loan)
        expect { service.approve }.to raise_error(
          LoanApprovalService::LoanAlreadyApprovedError,
          "Loan is already approved"
        )
      end
    end

    context "when loan is already rejected" do
      let(:loan) { create(:loan, :rejected) }

      it "raises LoanAlreadyRejectedError" do
        service = described_class.new(loan)
        expect { service.approve }.to raise_error(
          LoanApprovalService::LoanAlreadyRejectedError,
          "Loan is already rejected"
        )
      end
    end
  end

  describe "#reject" do
    let(:loan) { create(:loan) }

    it "rejects the loan" do
      service = described_class.new(loan)
      service.reject
      expect(loan.reload.status).to eq("rejected")
    end

    it "returns the loan on success" do
      service = described_class.new(loan)
      result = service.reject
      expect(result).to eq(loan)
    end

    context "when loan is already rejected" do
      let(:loan) { create(:loan, :rejected) }

      it "raises LoanAlreadyRejectedError" do
        service = described_class.new(loan)
        expect { service.reject }.to raise_error(
          LoanApprovalService::LoanAlreadyRejectedError,
          "Loan is already rejected"
        )
      end
    end

    context "when loan is already approved" do
      let(:loan) { create(:loan, :approved) }

      it "raises LoanAlreadyApprovedError" do
        service = described_class.new(loan)
        expect { service.reject }.to raise_error(
          LoanApprovalService::LoanAlreadyApprovedError,
          "Loan is already approved"
        )
      end
    end
  end
end
