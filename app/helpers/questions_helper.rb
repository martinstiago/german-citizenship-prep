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

  # Only a correct answer gets a message; a wrong one is shown by the colours alone.
  def feedback_text(question, answer)
    return unless feedback_result(question, answer) == "correct"

    t("questions.feedback.correct")
  end

  def scope_label(question)
    question.general? ? t("questions.show.general") : question.state
  end

  # The tag the list is filtered by: a subject slug, a Bundesland slug, or nil for all general questions.
  def active_tag
    @topic&.slug || @state&.parameterize
  end

  # Subject or Bundesland and search term carried between the list and a question.
  def catalogue_filter_params
    {tag: params[:tag].presence, q: params[:q].presence}.compact
  end

  # Catalogue list URL keeping the current tag and search, with changes applied. Passing a tag replaces the current one.
  def catalogue_path(**changes)
    questions_path({tag: active_tag, q: @query.presence}.merge(changes).compact)
  end

  # Link to another page of the same list, keeping every other parameter.
  def page_path(number)
    questions_path(request.query_parameters.merge("page" => number))
  end

  # Page numbers to show, with nil marking a gap ("…").
  def page_numbers(current, pages)
    return (1..pages).to_a if pages <= 7

    numbers = [1, 2, current - 1, current, current + 1, pages - 1, pages].select { |n| n.between?(1, pages) }.uniq.sort
    numbers.each_with_index.flat_map { |number, index| (index.zero? || number - numbers[index - 1] == 1) ? [number] : [nil, number] }
  end

  def nav_link_class(active)
    base = "flex items-center justify-between gap-3 rounded-lg px-3 py-2 text-sm transition-colors pointer-coarse:min-h-11 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent"
    return "#{base} bg-accent font-medium text-accent-ink" if active

    "#{base} text-ink hover:bg-page"
  end

  def filter_chip_class
    "inline-flex items-center gap-1.5 rounded-full border border-line bg-surface px-3 py-1 text-sm pointer-coarse:min-h-11 pointer-coarse:px-4 hover:border-accent focus-visible:outline-2 focus-visible:outline-accent"
  end

  def page_button_class(current)
    base = "grid min-w-9 place-items-center rounded-lg border px-3 py-1.5 text-sm font-medium tabular-nums pointer-coarse:min-h-11 pointer-coarse:min-w-11 focus-visible:outline-2 focus-visible:outline-accent"
    return "#{base} border-accent bg-accent text-accent-ink" if current

    "#{base} border-line bg-surface hover:border-accent"
  end

  # Previous/next in the pagination: text links, as tall as the page buttons.
  def page_step_class
    "grid place-items-center rounded-lg px-3 py-1.5 text-sm font-medium text-ink hover:text-accent pointer-coarse:min-h-11 focus-visible:outline-2 focus-visible:outline-accent"
  end

  def page_step_disabled_class
    "grid place-items-center px-3 py-1.5 text-sm text-ink-muted pointer-coarse:min-h-11"
  end

  # Small text links ("Zur Übersicht", "Filter zurücksetzen"): a comfortable tap height on touch screens.
  def text_link_class
    "inline-flex items-center text-ink-muted underline underline-offset-2 hover:text-accent pointer-coarse:min-h-11"
  end

  # Moving between questions and checking an answer only swaps the "question" frame in a browser. The native apps
  # take a full visit instead, replacing the current screen, so their bar shows the new title and Back still
  # returns to the list rather than to every question seen.
  def question_step_data
    return {turbo_frame: "_top", turbo_action: "replace"} if hotwire_native_app?

    {turbo_frame: "question", turbo_action: "advance"}
  end

  def tile_class
    "group flex flex-col gap-1 rounded-card border border-line bg-surface p-4 transition-colors hover:border-accent focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent"
  end
end
