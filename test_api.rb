require 'net/http'
require 'json'
require 'uri'

# Base URL of your API
BASE_URL = 'http://localhost:3000/api/v1'

def send_request(method, endpoint, payload = nil, token = nil)
  uri = URI("#{BASE_URL}#{endpoint}")
  
  # Choose the correct HTTP method
  case method.upcase
  when 'POST'
    request = Net::HTTP::Post.new(uri)
  when 'GET'
    request = Net::HTTP::Get.new(uri)
  when 'PATCH'
    request = Net::HTTP::Patch.new(uri)
  else
    raise "Unsupported method: #{method}"
  end

  # Set Headers
  request['Content-Type'] = 'application/json'
  request['Authorization'] = "Bearer #{token}" if token

  # Set Body if payload exists
  request.body = payload.to_json if payload

  # Send the request
  response = Net::HTTP.start(uri.hostname, uri.port) do |http|
    http.request(request)
  end

  # Return parsed JSON response
  JSON.parse(response.body) rescue response.body
end

puts "--- Task Manager API Test Script ---"
puts "Generating a random user..."
random_email = "user#{rand(10000)}@example.com"
password = "password123"

puts "\n1. Registering user: #{random_email}"
register_response = send_request('POST', '/register', { 
  email: random_email, 
  password: password, 
  password_confirmation: password 
})
token = register_response['token']
puts "Success! Got Token: #{token[0..15]}..."

puts "\n2. Creating a new Project..."
project_response = send_request('POST', '/projects', { 
  project: { name: "Automated Script Project" } 
}, token)
project_id = project_response['data']['id']
puts "Success! Created Project ID: #{project_id}"

puts "\n3. Creating a Task for Project #{project_id}..."
task_response = send_request('POST', "/projects/#{project_id}/tasks", {
  task: {
    title: "Run Ruby Script",
    description: "Successfully tested the API via Ruby",
    status: "todo",
    due_date: "2026-12-31"
  }
}, token)
task_id = task_response['data']['id']
puts "Success! Created Task ID: #{task_id}"

puts "\n4. Fetching all Projects (with tasks)..."
get_projects_response = send_request('GET', '/projects', nil, token)

# Pretty print the final result
puts "\n--- Final Data from Server ---"
puts JSON.pretty_generate(get_projects_response)
