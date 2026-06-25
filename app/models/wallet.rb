class Wallet < ApplicationRecord
  WALLET_TYPES = %w[cash bank credit_card].freeze

  belongs_to :user
  has_many :transactions, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validates :wallet_type, presence: true, inclusion: { in: WALLET_TYPES }

  def wallet_type_label
    wallet_type.humanize
  end
end
