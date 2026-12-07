class ComparisonsController < ApplicationController
  def show
    @crafts = Craft.order(:title)
    @left = Craft.find_by(id: params[:left])
    @right = Craft.find_by(id: params[:right])
    @comparison = TextComparison.new(@left.output, @right.output) if @left && @right
  end
end
