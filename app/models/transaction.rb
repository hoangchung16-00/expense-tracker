class Transaction < ApplicationRecord
  TRANSACTION_TYPES = %w[income expense].freeze

  belongs_to :user
  belongs_to :category
  belongs_to :wallet

  validates :amount_cents, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :transaction_type, presence: true, inclusion: { in: TRANSACTION_TYPES }
  validates :occurred_on, presence: true
  validate :category_belongs_to_user
  validate :wallet_belongs_to_user
  validate :transaction_type_matches_category

  before_validation :sync_transaction_type_from_category, if: -> { category.present? }

  scope :incomes, -> { where(transaction_type: "income") }
  scope :expenses, -> { where(transaction_type: "expense") }
  scope :for_month, ->(date) {
    start_date = date.beginning_of_month
    end_date = date.end_of_month
    where(occurred_on: start_date..end_date)
  }
  scope :recent, -> { order(occurred_on: :desc, created_at: :desc) }

  private
    def category_belongs_to_user
      return if category.blank? || user.blank?

      errors.add(:category, "must belong to you") if category.user_id != user_id
    end

    def wallet_belongs_to_user
      return if wallet.blank? || user.blank?

      errors.add(:wallet, "must belong to you") if wallet.user_id != user_id
    end

    def transaction_type_matches_category
      return if category.blank? || transaction_type.blank?

      errors.add(:transaction_type, "must match category type") if category.kind != transaction_type
    end

    def sync_transaction_type_from_category
      self.transaction_type = category.kind
    end
end
