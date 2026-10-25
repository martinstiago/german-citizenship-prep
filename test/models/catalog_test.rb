require "test_helper"
require "csv"

# Guards the mirrored BAMF catalogue (db/seeds/questions.csv) against regressions and data corruption.
class CatalogTest < ActiveSupport::TestCase
  CSV_PATH = Rails.root.join("db/seeds/questions.csv")
  TOPICS_CSV_PATH = Rails.root.join("db/seeds/question_topics.csv")
  TOPICS_PATH = Rails.root.join("db/seeds/topics.yml")
  STATES = Question::STATES
  # Lost line breaks show up as a lowercase letter directly followed by an uppercase one, e.g. "BundesrepubliknDeutschland".
  LINE_BREAK_ARTEFACT = /[a-zäöüß]n[A-ZÄÖÜ]/
  ROWS = CSV.read(CSV_PATH, headers: true).map(&:to_h).freeze
  TOPIC_ROWS = CSV.read(TOPICS_CSV_PATH, headers: true).map(&:to_h).freeze
  TOPIC_SLUGS = YAML.load_file(TOPICS_PATH).pluck("slug").freeze

  test "contains 300 general questions and 10 per Bundesland" do
    general = ROWS.select { |row| row["State"].blank? }
    assert_equal 300, general.size
    assert_equal (1..300).to_a, general.map { |row| row["Number"].to_i }

    STATES.each do |state|
      rows = ROWS.select { |row| row["State"] == state }
      assert_equal (1..10).to_a, rows.map { |row| row["Number"].to_i }, "#{state} should have 10 questions"
    end

    assert_equal 460, ROWS.size
  end

  test "every question has four answers, text or image, and exactly one correct" do
    ROWS.each do |row|
      label = "#{row["State"].presence || "general"} #{row["Number"]}"
      answers = (1..4).map { |n| [row["Answer #{n}"], row["Answer #{n} Image"]] }

      answers.each_with_index do |(text, image), index|
        assert text.present? || image.present?, "#{label}: answer #{index + 1} has neither text nor image"
      end

      assert_includes %w[1 2 3 4], row["Correct answer"], "#{label}: correct answer must be 1..4"
    end
  end

  test "question texts have no line-break artefacts or truncation" do
    ROWS.each do |row|
      label = "#{row["State"].presence || "general"} #{row["Number"]}"
      assert_no_match LINE_BREAK_ARTEFACT, row["Question"], "#{label} looks like a lost line break"
      assert_match(/[.?!:)"”]\z/, row["Question"].strip, "#{label} looks truncated")
    end
  end

  test "referenced images exist" do
    ROWS.each do |row|
      paths = [row["Image"], *(1..4).map { |n| row["Answer #{n} Image"] }].compact_blank
      paths.each do |path|
        assert Rails.root.join("app/assets/images", path).exist?, "missing image #{path}"
      end
    end
  end

  test "every question is assigned exactly one topic from topics.yml" do
    questions = ROWS.map { |row| [row["State"].to_s, row["Number"].to_i] }.sort
    assignments = TOPIC_ROWS.map { |row| [row["State"].to_s, row["Number"].to_i] }.sort
    assert_equal questions, assignments, "question_topics.csv must list each question exactly once"

    TOPIC_ROWS.each do |row|
      assert_includes TOPIC_SLUGS, row["Topic"], "unknown topic #{row["Topic"]} for #{row["State"].presence || "general"} #{row["Number"]}"
    end
  end

  test "state questions are all filed under Landeskunde" do
    state_rows = TOPIC_ROWS.select { |row| row["State"].present? }
    assert_equal 160, state_rows.size
    assert state_rows.all? { |row| row["Topic"] == "landeskunde" }
  end

  test "catalog metadata records source and version" do
    assert_match %r{\Ahttps://oet\.bamf\.de/}, CATALOG_META["source_url"]
    assert CATALOG_META["stand"].present?
    assert CATALOG_META["retrieved_on"].present?
  end
end
