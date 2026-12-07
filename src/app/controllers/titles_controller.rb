class TitlesController < ApplicationController
  def show
    @title = params[:title].to_s
    @versions = Craft.versions_of(@title).to_a
    head :not_found if @versions.empty?
  end
end
