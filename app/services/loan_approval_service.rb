class LoanApprovalService
  class LoanAlreadyApprovedError < StandardError; end
  class LoanAlreadyRejectedError < StandardError; end

  def initialize(loan)
    @loan = loan
  end

  def approve
    raise LoanAlreadyApprovedError, "Loan is already approved" if @loan.approved?
    raise LoanAlreadyRejectedError, "Loan is already rejected" if @loan.rejected?
    @loan.approve!
    @loan
  end

  def reject
    raise LoanAlreadyApprovedError, "Loan is already approved" if @loan.approved?
    raise LoanAlreadyRejectedError, "Loan is already rejected" if @loan.rejected?
    @loan.reject!
    @loan
  end
end
