require 'rails_helper'

RSpec.describe Loan, type: :model do
  describe "associations" do
    it { should belong_to(:user) }
  end

  describe "enums" do
    it { should define_enum_for(:status).with_values(pending: 0, approved: 1, rejected: 2) }
  end

  describe "validations" do
    it { should validate_presence_of(:mrp) }
    it { should validate_presence_of(:dp) }
    it { should validate_presence_of(:police_number) }
    it { should validate_presence_of(:machine_number) }
    it { should validate_presence_of(:status) }

    it "validates that dp is less than mrp" do
      loan = build(:loan, dp: 15000000, mrp: 10000000)
      expect(loan).not_to be_valid
      expect(loan.errors[:dp]).to include("must be less than MRP")
    end
  end

  describe "uniqueness" do
    subject { build(:loan) }

    it { should validate_uniqueness_of(:police_number).case_insensitive }
    it { should validate_uniqueness_of(:machine_number).case_insensitive }
  end

  describe "scopes" do
    describe ".by_user_id_and_police_number" do
      it "returns the loan with the given user_id and police_number" do
        loan = create(:loan)
        expect(Loan.by_user_id_and_police_number(loan.user_id, loan.police_number)).to eq(loan)
      end
    end
  end

  describe "methods" do
    describe "#approve!" do
      it "approves the loan" do
        loan = create(:loan, status: :pending)
        expect(loan.approve!).to be true
        expect(loan.reload.status).to eq("approved")
      end

      it "returns false if the loan is already approved" do
        loan = create(:loan, status: :approved)
        expect(loan.approve!).to be false
      end
    end

    describe "#reject!" do
      it "rejects the loan" do
        loan = create(:loan, status: :pending)
        expect(loan.reject!).to be true
        expect(loan.reload.status).to eq("rejected")
      end

      it "returns false if the loan is already rejected" do
        loan = create(:loan, status: :rejected)
        expect(loan.reject!).to be false
      end

      it "returns false if the loan is already approved" do
        loan = create(:loan, status: :approved)
        expect(loan.reject!).to be false
      end
    end
  end
end
