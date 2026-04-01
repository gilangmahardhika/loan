class Loan < ApplicationRecord
  belongs_to :user

  enum :status, { pending: 0, approved: 1, rejected: 2 }

  validates :mrp, :dp, :police_number, :machine_number, :status, presence: true
  validates :police_number, :machine_number, uniqueness: { case_sensitive: false }
  validate :dp_should_be_less_than_mrp

  def self.by_user_id_and_police_number(user_id, police_number)
    find_by(user_id: user_id, police_number: police_number)
  end

  def dp_should_be_less_than_mrp
    if mrp.present? && dp.present? && dp >= mrp
      errors.add(:dp, "must be less than MRP")
    end
  end

  def approve!
    return false if approved?
    update!(status: :approved)
  end

  def reject!
    return false if rejected? || approved?
    update!(status: :rejected)
  end
end
