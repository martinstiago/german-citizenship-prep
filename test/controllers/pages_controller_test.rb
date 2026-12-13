require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "privacy notice is public and says no data is collected" do
    get privacy_url
    assert_response :success
    assert_select "h1", "Datenschutzerklärung"
    assert_select "article", /keine persönlichen Daten/
  end

  test "privacy notice shows the operator contact only when configured" do
    get privacy_url
    assert_select "article", /keine Kontaktadresse/

    with_env("PRIVACY_CONTACT" => "Erika Mustermann, erika@example.test") do
      get privacy_url
      assert_select "article", /Erika Mustermann/
    end
  end

  test "web pages link to it from the footer" do
    get root_url
    assert_select "footer a[href=?]", privacy_path
  end

  test "the footer credits the author and says the site is not affiliated with the BAMF" do
    get root_url
    assert_select "footer a[href='https://github.com/martinstiago']", "Tiago Araújo"
    assert_select "footer", /nicht mit dem Bundesamt für Migration und Flüchtlinge \(BAMF\) verbunden/
    assert_select "footer", /Alle Rechte an den Fragen.*beim BAMF/
  end

  test "the apps have no footer, so the start page carries the notice itself" do
    get root_url, headers: {"User-Agent" => "Einbuergerungstest Hotwire Native Android; Turbo Native Android"}
    assert_select "footer", 0
    assert_select "main", /nicht mit dem Bundesamt/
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
