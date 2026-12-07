class PagesController < ApplicationController
  def about
    @operations = StringCraft::Registry.default
  end

  def contact
  end
end
