require "csv"

class ReportsController < ApplicationController
  def export
    @date = parsed_date
    transactions = current_user.transactions
      .includes(:category, :wallet)
      .for_month(@date)
      .recent

    csv_data = CSV.generate(headers: true) do |csv|
      csv << [ "Date", "Type", "Category", "Amount (VND)", "Wallet", "Note" ]

      transactions.each do |transaction|
        csv << [
          transaction.occurred_on,
          transaction.transaction_type,
          transaction.category.name,
          transaction.amount_cents,
          transaction.wallet.name,
          transaction.note
        ]
      end
    end

    send_data csv_data,
      filename: "expenses-#{@date.strftime('%Y-%m')}.csv",
      type: "text/csv"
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
