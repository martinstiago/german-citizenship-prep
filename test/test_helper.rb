ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module CatalogBuilder
  # A complete question: four answers, the first one correct.
  def create_question(number:, state: nil)
    question = Question.new(number: number, state: state, body: "Frage #{number}")
    (1..4).each { |n| question.alternatives.build(number: n, body: "Antwort #{n}", correct: n == 1) }
    question.save!
    question
  end

  # Enough questions for a full 33-question mock test: 30 general (with the fixtures) and 3 for Berlin.
  def fill_catalogue_for_mock_test
    (100..129).each { |number| create_question(number: number) }
    (100..102).each { |number| create_question(number: number, state: "Berlin") }
  end
end

module ActiveSupport
  class TestCase
    include CatalogBuilder

    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end

class ActionDispatch::IntegrationTest
  include CatalogBuilder
end
