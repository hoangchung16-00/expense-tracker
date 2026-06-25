class Budget < ApplicationRecord
  belongs_to :user
  belongs_to :category

  validates :amount_cents, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :month, presence: true, inclusion: { in: 1..12 }
  validates :year, presence: true, numericality: { only_integer: true, greater_than: 2000 }
  validates :category_id, uniqueness: { scope: [ :user_id, :month, :year ] }
  validate :category_must_be_expense
  validate :category_belongs_to_user

  def spent_cents
    user.transactions.expenses
      .where(category_id: category_id)
      .for_month(Date.new(year, month, 1))
      .sum(:amount_cents)
  end

  def percentage_spent
    return 0 if amount_cents.zero?

    ((spent_cents.to_f / amount_cents) * 100).round(1)
  end

  def period_label
    Date.new(year, month, 1).strftime("%B %Y")
  end

  private
    def category_must_be_expense
      return if category.blank?

      errors.add(:category, "must be an expense category") unless category.expense?
    end

    def category_belongs_to_user
      return if category.blank? || user.blank?

      errors.add(:category, "must belong to you") if category.user_id != user_id
    end
end
