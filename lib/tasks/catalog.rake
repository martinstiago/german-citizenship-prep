require "csv"

def import_topics
  topics = YAML.load_file(Rails.root.join("db/seeds/topics.yml"))
  topics.each do |attributes|
    Topic.find_or_initialize_by(slug: attributes.fetch("slug")).update!(attributes.slice("name", "area", "position"))
  end
  Topic.where.not(slug: topics.pluck("slug")).destroy_all

  # Assignments are rebuilt from the CSV on every run, so the join table always mirrors it.
  QuestionTopic.delete_all
  CSV.read(Rails.root.join("db/seeds/question_topics.csv"), headers: true).each do |row|
    question = Question.find_by!(state: row["State"].presence, number: Integer(row["Number"]))
    QuestionTopic.create!(question: question, topic: Topic.find_by!(slug: row["Topic"]))
  end
end

namespace :catalog do
  desc "Idempotently import db/seeds/questions.csv, topics.yml and question_topics.csv"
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

      import_topics
      puts "Imported #{rows.size} questions (#{Question.general.count} general, #{Question.where.not(state: nil).count} state)"
    end
  end
end
