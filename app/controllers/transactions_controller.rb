class TransactionsController < ApplicationController
  before_action :set_transaction, only: %i[ edit update destroy ]

  def index
    @date = parsed_date
    @transactions = current_user.transactions
      .includes(:category, :wallet)
      .for_month(@date)
      .recent
  end

  def new
    @transaction = current_user.transactions.build(
      occurred_on: Date.current,
      transaction_type: params[:transaction_type] || "expense"
    )
    load_form_collections
  end

  def create
    @transaction = current_user.transactions.build(transaction_params)

    if @transaction.save
      respond_to do |format|
        format.html { redirect_to transactions_path(month: @transaction.occurred_on.month, year: @transaction.occurred_on.year), notice: "Transaction was successfully created." }
        format.turbo_stream
      end
    else
      load_form_collections
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.turbo_stream { render :new, status: :unprocessable_entity }
      end
    end
  end

  def edit
    load_form_collections
  end

  def update
    if @transaction.update(transaction_params)
      redirect_to transactions_path(month: @transaction.occurred_on.month, year: @transaction.occurred_on.year), notice: "Transaction was successfully updated."
    else
      load_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    month = @transaction.occurred_on
    @transaction.destroy
    redirect_to transactions_path(month: month.month, year: month.year), notice: "Transaction was successfully deleted."
  end

  private
    def set_transaction
      @transaction = current_user.transactions.find(params[:id])
    end

    def parsed_date
      if params[:month].present? && params[:year].present?
        Date.new(params[:year].to_i, params[:month].to_i, 1)
      else
        Date.current
      end
    rescue ArgumentError
      Date.current
    end

    def load_form_collections
      @categories = current_user.categories.where(kind: @transaction.transaction_type).order(:name)
      @wallets = current_user.wallets.order(:name)
    end

    def transaction_params
      params.require(:transaction).permit(:amount_cents, :category_id, :wallet_id, :transaction_type, :occurred_on, :note)
    end
end
