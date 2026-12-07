class ComparisonsController < ApplicationController
  def show
    @crafts = Craft.order(:title, :version)
    @left = Craft.find_by(id: params[:left])
    @right = Craft.find_by(id: params[:right])
    return unless @left && @right
    @comparison = TextComparison.new(@left.output, @right.output)
    @diff = StringCraft::Diff.new(@left.output, @right.output)
  rescue StringCraft::DiffTooLarge => e
    @diff_error = e.message
  end
end
