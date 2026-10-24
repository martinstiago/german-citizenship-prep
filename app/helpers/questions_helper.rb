module QuestionsHelper
  # Returns the data-result value for an alternative once an answer has been given (nil before that).
  def answer_result(alternative, answer)
    return if answer.nil?
    return "correct" if alternative.correct?
    return "wrong" if alternative.number == answer

    "dim"
  end

  def feedback_result(question, answer)
    return if answer.nil?

    (answer == question.correct_alternative.number) ? "correct" : "wrong"
  end

  def feedback_text(question, answer)
    return if answer.nil?
    return t("questions.feedback.correct") if answer == question.correct_alternative.number

    t("questions.feedback.wrong", number: question.correct_alternative.number)
  end

  def scope_label(question)
    question.general? ? t("questions.show.general") : question.state
  end
end
