require "csv"

CSV.foreach(Rails.root.join("db/seeds/questions.csv"), headers: true) do |row|
  question = Question.new(
    number: row["Number"],
    state: row["State"].presence,
    body: row["Question"]
  )

  question.save!

  [1, 2, 3, 4].each do |alternative_number|
    alternative = Alternative.new(
      question: question,
      number: alternative_number,
      body: row["Answer #{alternative_number}"],
      correct: row["Correct answer"].to_i == alternative_number
    )

    alternative.save!
  end
end
