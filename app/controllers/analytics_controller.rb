class AnalyticsController < ApplicationController
  def show
    @date = parsed_date

    @expense_by_category = current_user.transactions.expenses
      .for_month(@date)
      .joins(:category)
      .group("categories.name")
      .sum(:amount_cents)

    @monthly_summary = (0..5).map do |months_ago|
      date = @date.beginning_of_month - months_ago.months
      transactions = current_user.transactions.for_month(date)
      {
        label: date.strftime("%b %Y"),
        income: transactions.incomes.sum(:amount_cents),
        expense: transactions.expenses.sum(:amount_cents)
      }
    end.reverse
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
end
