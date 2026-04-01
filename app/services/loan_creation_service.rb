class LoanCreationService
  class LoanCreationError < StandardError; end
  class UserNotFoundError < StandardError; end

  def initialize(params)
    @params = params
  end

  def create_loan
    user = User.find_by(id: @params[:user_id])
    raise UserNotFoundError, "User not found" if user.nil?

    loan = Loan.new(@params)
    if loan.save
      loan
    else
      raise LoanCreationError, loan.errors.full_messages.join(", ")
    end
  end
end
