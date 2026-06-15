class Api::V1::TasksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project, except: [:index]
  before_action :set_task, only: [:show, :update, :destroy]

  def index
    if params[:project_id]
      set_project
      tasks = @project.tasks
    else
      tasks = current_user.tasks
    end
    render json: TaskSerializer.new(tasks).serializable_hash.to_json
  end

  def show
    render json: TaskSerializer.new(@task).serializable_hash.to_json
  end

  def create
    task = @project.tasks.new(task_params)

    if task.save
      render json: TaskSerializer.new(task).serializable_hash.to_json, status: :created
    else
      render json: task.errors, status: :unprocessable_entity
    end
  end

  def update
    if @task.update(task_params)
      render json: TaskSerializer.new(@task).serializable_hash.to_json
    else
      render json: @task.errors, status: :unprocessable_entity
    end
  end

  def destroy
    @task.destroy
    render json: { message: "Deleted" }
  end

  private

  def set_project
    @project = current_user.projects.find(params[:project_id])
  end

  def set_task
    @task = @project.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :status, :due_date)
  end
end