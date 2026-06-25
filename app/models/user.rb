class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :categories, dependent: :destroy
  has_many :transactions, dependent: :destroy
  has_many :wallets, dependent: :destroy
  has_many :budgets, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true

  DEFAULT_CATEGORIES = [
    { name: "Food", kind: "expense", color: "#ef4444" },
    { name: "Transport", kind: "expense", color: "#f97316" },
    { name: "Shopping", kind: "expense", color: "#eab308" },
    { name: "Entertainment", kind: "expense", color: "#a855f7" },
    { name: "Salary", kind: "income", color: "#22c55e" },
    { name: "Freelance", kind: "income", color: "#14b8a6" },
    { name: "Investment", kind: "income", color: "#3b82f6" }
  ].freeze

  DEFAULT_WALLETS = [
    { name: "Cash", wallet_type: "cash" },
    { name: "Bank Account", wallet_type: "bank" },
    { name: "Credit Card", wallet_type: "credit_card" }
  ].freeze

  def seed_default_categories!
    DEFAULT_CATEGORIES.each do |attrs|
      categories.find_or_create_by!(name: attrs[:name]) do |category|
        category.kind = attrs[:kind]
        category.color = attrs[:color]
      end
    end
  end

  def seed_default_wallets!
    DEFAULT_WALLETS.each do |attrs|
      wallets.find_or_create_by!(name: attrs[:name]) do |wallet|
        wallet.wallet_type = attrs[:wallet_type]
      end
    end
  end
end
