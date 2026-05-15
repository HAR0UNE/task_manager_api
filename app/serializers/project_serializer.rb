class ProjectSerializer
  include JSONAPI::Serializer

  attributes :name

  # This allows us to include the list of tasks inside a project request!
  has_many :tasks
end
