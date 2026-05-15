class TaskSerializer
  include JSONAPI::Serializer

  attributes :title, :description, :status, :due_date

  # Custom Logic: Is this task late?
  attribute :is_overdue do |object|
    object.due_date.present? && object.due_date < Date.today && object.status != "completed"
  end

  # Custom Logic: Shorten the description for a "preview"
  attribute :summary do |object|
    object.description&.truncate(50)
  end

  attribute :formatted_due_date do |object|
    object.due_date&.strftime("%B %d, %Y")
  end

  belongs_to :project
end
