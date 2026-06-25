class Category < ApplicationRecord
  KINDS = %w[income expense].freeze

  belongs_to :user
  has_many :transactions, dependent: :restrict_with_error
  has_many :budgets, dependent: :destroy

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validates :kind, presence: true, inclusion: { in: KINDS }
  validates :color, presence: true

  scope :incomes, -> { where(kind: "income") }
  scope :expenses, -> { where(kind: "expense") }

  def income?
    kind == "income"
  end

  def expense?
    kind == "expense"
  end
end
