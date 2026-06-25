class BudgetsController < ApplicationController
  before_action :set_budget, only: %i[ edit update destroy ]

  def index
    @date = parsed_date
    @budgets = current_user.budgets
      .includes(:category)
      .where(month: @date.month, year: @date.year)
      .joins(:category)
      .order("categories.name")
  end

  def new
    @budget = current_user.budgets.build(
      month: parsed_date.month,
      year: parsed_date.year
    )
    @categories = current_user.categories.expenses.order(:name)
  end

  def create
    @budget = current_user.budgets.build(budget_params)

    if @budget.save
      redirect_to budgets_path(month: @budget.month, year: @budget.year), notice: "Budget was successfully created."
    else
      @categories = current_user.categories.expenses.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = current_user.categories.expenses.order(:name)
  end

  def update
    if @budget.update(budget_params)
      redirect_to budgets_path(month: @budget.month, year: @budget.year), notice: "Budget was successfully updated."
    else
      @categories = current_user.categories.expenses.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    month = @budget.month
    year = @budget.year
    @budget.destroy
    redirect_to budgets_path(month: month, year: year), notice: "Budget was successfully deleted."
  end

  private
    def set_budget
      @budget = current_user.budgets.find(params[:id])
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

    def budget_params
      params.require(:budget).permit(:category_id, :amount_cents, :month, :year)
    end
end
