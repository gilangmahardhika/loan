module Api
  module V1
    class LoansController < ApplicationController
      before_action :find_loan, only: [ :approve, :reject ]

      def create
        begin
          loan = LoanCreationService.new(loan_params).create_loan
          render json: creation_response(loan), status: :created
        rescue LoanCreationService::UserNotFoundError => e
          render json: error_response("user_not_found", e.message), status: :not_found
        rescue LoanCreationService::LoanCreationError, ActiveRecord::RecordInvalid => e
          render json: error_response("loan_creation_error", e.message), status: :unprocessable_entity
        end
      end

      def approve
        if @loan.present?
          begin
            @loan = LoanApprovalService.new(@loan).approve
            render json: approval_response("approved"), status: :ok
          rescue LoanApprovalService::LoanAlreadyApprovedError => e
            render json: error_response("loan_already_approved", e.message), status: :unprocessable_entity
          end
        else
          render json: error_response("loan_not_found", "Loan not found"), status: :not_found
        end
      end

      def reject
        if @loan.present?
          begin
            @loan = LoanApprovalService.new(@loan).reject
            render json: approval_response("rejected"), status: :ok
          rescue LoanApprovalService::LoanAlreadyApprovedError => e
            render json: error_response("loan_already_approved", e.message), status: :unprocessable_entity
          rescue LoanApprovalService::LoanAlreadyRejectedError => e
            render json: error_response("loan_already_rejected", e.message), status: :unprocessable_entity
          end
        else
          render json: error_response("loan_not_found", "Loan not found"), status: :not_found
        end
      end

      private

      def loan_params
        params.permit(:user_id, :mrp, :dp, :police_number, :machine_number)
      end

      def approval_params
        params.permit(:user_id, :police_number)
      end

      def find_loan
        @loan = Loan.by_user_id_and_police_number(approval_params[:user_id], approval_params[:police_number])
      end

      def creation_response(loan)
        { user_id: loan.user_id, loans: [ loan.attributes.merge("status" => "submitted") ] }
      end

      def approval_response(action)
        { user_id: @loan.user_id, police_number: @loan.police_number, message: "Loan #{action} successfully" }
      end

      def error_response(error, error_description)
        { error: error, error_description: error_description }
      end
    end
  end
end
