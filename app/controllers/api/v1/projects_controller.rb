class Api::V1::ProjectsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project, only: [:show, :update, :destroy]

  def index
    # .includes(:tasks) prevents the N+1 problem by fetching all tasks in one query!
    projects = current_user.projects.includes(:tasks)
    render json: ProjectSerializer.new(projects).serializable_hash.to_json
  end

  def show
    render json: ProjectSerializer.new(@project).serializable_hash.to_json
  end

  def create
    project = current_user.projects.new(project_params)

    if project.save
      render json: ProjectSerializer.new(project).serializable_hash.to_json, status: :created
    else
      render json: project.errors, status: :unprocessable_entity
    end
  end

  def update
    if @project.update(project_params)
      render json: ProjectSerializer.new(@project).serializable_hash.to_json
    else
      render json: @project.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @project.destroy
    render json: { message: "Deleted" }
  end

  private

  def set_project
    @project = current_user.projects.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name)
  end
end