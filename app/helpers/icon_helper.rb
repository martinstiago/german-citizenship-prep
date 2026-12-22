module IconHelper
  ICONS = %i[check x_mark chevron_left chevron_right list search sun moon globe].freeze

  # Inline Heroicons (outline). Pass complete class strings via css:, never interpolated utilities.
  def icon(name, css: "size-5")
    raise ArgumentError, "unknown icon #{name.inspect}" unless ICONS.include?(name.to_sym)

    render "icons/#{name}", css: css
  end
end
