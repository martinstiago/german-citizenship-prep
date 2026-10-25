module MockTestsHelper
  # Complete class strings per outcome, so Tailwind sees every class (no interpolation).
  def pass_status_icon(passed)
    if passed
      icon :check, css: "size-5 text-success"
    else
      icon :x_mark, css: "size-5 text-danger"
    end
  end
end
