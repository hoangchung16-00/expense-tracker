class DashboardController < ApplicationController
  def show
    @date = parsed_date
    @wallet_id = params[:wallet_id]

    transactions = scoped_transactions
    month_transactions = transactions.for_month(@date)

    @total_income = transactions.incomes.sum(:amount_cents)
    @total_expense = transactions.expenses.sum(:amount_cents)
    @balance = @total_income - @total_expense

    @month_income = month_transactions.incomes.sum(:amount_cents)
    @month_expense = month_transactions.expenses.sum(:amount_cents)
    @month_balance = @month_income - @month_expense

    @recent_transactions = transactions.includes(:category, :wallet).recent.limit(10)
    @wallets = current_user.wallets.order(:name)
    @budgets = current_user.budgets
      .includes(:category)
      .where(month: @date.month, year: @date.year)
      .joins(:category)
      .where(categories: { kind: "expense" })
  end

  private
    def parsed_date
      if params[:month].present? && params[:year].present?
        Date.new(params[:year].to_i, params[:month].to_i, 1)
      else
        Date.current
      end
    rescue ArgumentError
      Date.current
    end

    def scoped_transactions
      scope = current_user.transactions
      scope = scope.where(wallet_id: @wallet_id) if @wallet_id.present?
      scope
    end
end
