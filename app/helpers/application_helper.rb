module ApplicationHelper
  def format_vnd(amount_cents)
    number_to_currency(amount_cents, unit: "₫", precision: 0, format: "%n %u")
  end

  def transaction_type_badge_class(transaction_type)
    transaction_type == "income" ? "bg-green-100 text-green-700" : "bg-red-100 text-red-700"
  end

  def kind_badge_class(kind)
    kind == "income" ? "bg-green-100 text-green-700" : "bg-red-100 text-red-700"
  end

  def budget_progress_class(percentage)
    if percentage > 100
      "bg-red-500"
    elsif percentage >= 80
      "bg-yellow-500"
    else
      "bg-green-500"
    end
  end
end
