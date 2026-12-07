class CraftsController < ApplicationController
  def index
    @titles = Craft.order(created_at: :desc, id: :desc).limit(500).group_by(&:title)
  end

  def show
    @craft = Craft.find(params[:id])
  end

  def create
    @workshop = CraftWorkshop.from_params(params)
    @craft = Craft.new(title: params[:title].to_s.strip, input: @workshop.input, pipeline: @workshop.pipeline.to_h)
    if @workshop.error.nil? && @craft.save
      redirect_to @craft, notice: "Saved “#{@craft.label}”."
    else
      render 'workshop/show', status: :unprocessable_content
    end
  end

  def destroy
    craft = Craft.find(params[:id])
    craft.destroy
    redirect_to crafts_path, notice: "Deleted “#{craft.label}”."
  end
end
