require "csv"

namespace :catalog do
  desc "Idempotently import db/seeds/questions.csv (keyed by state + number)"
  task import: :environment do
    rows = CSV.read(Rails.root.join("db/seeds/questions.csv"), headers: true)

    ActiveRecord::Base.transaction do
      seen_keys = rows.map { |row| [row["State"].presence, Integer(row["Number"])] }

      rows.each do |row|
        question = Question.find_or_initialize_by(state: row["State"].presence, number: Integer(row["Number"]))
        question.body = row["Question"]
        question.image = row["Image"].presence
        # Validated once all four alternatives exist, see below.
        question.save!(validate: false)

        (1..4).each do |n|
          question.alternatives.find_or_initialize_by(number: n).update!(
            body: row["Answer #{n}"].presence,
            image: row["Answer #{n} Image"].presence,
            correct: row["Correct answer"].to_i == n
          )
        end

        question.reload.save!
      end

      Question.find_each do |question|
        question.destroy! unless seen_keys.include?([question.state, question.number])
      end

      puts "Imported #{rows.size} questions (#{Question.general.count} general, #{Question.where.not(state: nil).count} state)"
    end
  end
end
