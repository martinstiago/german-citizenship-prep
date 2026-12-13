class PagesController < ApplicationController
  # Static information pages. The operator's contact for the privacy notice comes from the environment
  # (PRIVACY_CONTACT), so no personal details live in the repository.
  def privacy
    @contact = ENV["PRIVACY_CONTACT"].presence
  end
end
