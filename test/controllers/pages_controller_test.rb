require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "privacy notice is public and says there is no tracking" do
    get privacy_url
    assert_response :success
    assert_select "h1", "Privacy policy"
    assert_select "article", /use no analytics or tracking services/
  end

  test "privacy notice shows the operator contact only when configured" do
    get privacy_url
    assert_select "article", /No contact address/

    with_env("PRIVACY_CONTACT" => "Erika Mustermann, erika@example.test") do
      get privacy_url
      assert_select "article", /Erika Mustermann/
    end
  end

  test "the previously published German address still leads to it" do
    get "/datenschutz"
    assert_redirected_to "/privacy"
  end

  test "web pages link to it from the footer" do
    get root_url
    assert_select "footer a[href=?]", privacy_path
  end

  test "the footer credits the author and says the site is not affiliated with the BAMF" do
    get root_url
    assert_select "footer a[href='https://github.com/martinstiago']", "Tiago Araújo"
    assert_select "footer", /not affiliated with.*\(BAMF\)/
    assert_select "footer", /BAMF holds all rights to the questions/
  end

  test "the apps have no footer, so the start page carries the notice itself" do
    get root_url, headers: {"User-Agent" => "Einbuergerungstest Hotwire Native Android; Turbo Native Android"}
    assert_select "footer", 0
    assert_select "main", /not affiliated with/
  end

  private

  def with_env(vars)
    old = vars.keys.to_h { |k| [k, ENV[k]] }
    vars.each { |k, v| ENV[k] = v }
    yield
  ensure
    old.each { |k, v| ENV[k] = v }
  end
end
