class WorkshopController < ApplicationController
  def show
    @workshop = if params[:from].present?
                  craft = Craft.find(params[:from])
                  @title = craft.title
                  CraftWorkshop.new(craft.input, craft.craft_pipeline)
                else
                  CraftWorkshop.new
                end
  end

  def update
    @workshop = CraftWorkshop.from_params(params)
                             .apply(params[:command], operation: params[:operation], argument: params[:argument])
    render :show, status: (@workshop.error ? :unprocessable_content : :ok)
  end
end
