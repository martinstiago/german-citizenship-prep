require "test_helper"

class RubyVersionTest < ActiveSupport::TestCase
  test "the Docker image uses the Ruby from .ruby-version" do
    version = Rails.root.join(".ruby-version").read.strip

    assert_includes Rails.root.join("Dockerfile").read, "FROM docker.io/library/ruby:#{version}-slim@sha256:"
  end
end
