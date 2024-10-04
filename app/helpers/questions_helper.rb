module QuestionsHelper
  def alternative_background(alternative, selected_alternative)
    return "bg-gray-100" unless selected_alternative

    if alternative.correct?
      "bg-green-300"
    elsif alternative == selected_alternative
      "bg-red-300"
    else
      "bg-gray-100"
    end
  end
end
