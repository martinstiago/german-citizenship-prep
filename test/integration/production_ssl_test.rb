require "test_helper"
require "open3"

# The production settings only apply when APP_HOST is set, and they cannot be changed inside a running test process,
# so boot the app in production mode in a subprocess and send it requests through the full Rack stack. (kamal-proxy,
# not Rails, redirects plain HTTP to HTTPS: with assume_ssl Rails trusts that the proxy already did.)
class ProductionSslTest < ActiveSupport::TestCase
  SCRIPT = <<~RUBY
    require "json"
    app = Rails.application
    call = ->(url) {
      status, headers, = app.call(Rack::MockRequest.env_for(url, "HTTP_HOST" => URI(url).host))
      {status:, location: headers["location"], hsts: headers["strict-transport-security"]}
    }
    puts JSON.generate(
      http_health: call.("http://app.example.test/up"),
      https_health: call.("https://app.example.test/up"),
      other_host: call.("https://evil.example.test/questions"),
      other_host_health: call.("http://evil.example.test/up")
    )
  RUBY

  def boot(app_host)
    env = {"RAILS_ENV" => "production", "SECRET_KEY_BASE_DUMMY" => "1", "APP_HOST" => app_host}.compact
    out, err, status = Open3.capture3(env, "bin/rails", "runner", SCRIPT, chdir: Rails.root.to_s)
    assert status.success?, err
    JSON.parse(out.lines.last, symbolize_names: true)
  end

  test "with APP_HOST: SSL assumed behind the proxy, HSTS, only that host, health check stays open" do
    r = boot("app.example.test")

    assert_equal 200, r[:http_health][:status]
    assert_equal 200, r[:https_health][:status]
    assert_includes r[:https_health][:hsts].to_s, "max-age="
    assert_equal 403, r[:other_host][:status]
    assert_equal 200, r[:other_host_health][:status]
  end

  test "without APP_HOST nothing is forced (plain HTTP on a private network)" do
    r = boot(nil)

    assert_equal 200, r[:http_health][:status]
    assert_nil r[:http_health][:hsts]
    assert_equal 200, r[:https_health][:status]
  end
end
