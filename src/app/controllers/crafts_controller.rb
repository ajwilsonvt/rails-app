class CraftsController < ApplicationController
  def index
    @crafts = Craft.order(created_at: :desc).limit(200)
  end

  def show
    @craft = Craft.find(params[:id])
  end

  def create
    @workshop = CraftWorkshop.from_params(params)
    @craft = Craft.new(title: params[:title].to_s.strip, input: @workshop.input, pipeline: @workshop.pipeline.to_h)
    if @workshop.error.nil? && @craft.save
      redirect_to @craft, notice: "Saved “#{@craft.title}”."
    else
      render 'workshop/show', status: :unprocessable_entity
    end
  end

  def destroy
    craft = Craft.find(params[:id])
    craft.destroy
    redirect_to crafts_path, notice: "Deleted “#{craft.title}”."
  end
end
