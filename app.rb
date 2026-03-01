require "sinatra"

set :bind, "0.0.0.0"
set :host_authorization, { permitted_hosts: [] }

tasks = []

get "/" do
  @tasks = tasks
  erb :index
end

post "/add" do
  tasks << params[:task]
  redirect "/"
end

__END__

@@index
<!DOCTYPE html>
<html>
<head>
  <title>Todo App</title>
</head>
<body>
  <h1>My Todo List</h1>

  <form action="/add" method="post">
    <input type="text" name="task" required>
    <button type="submit">Add</button>
  </form>

  <ul>
    <% @tasks.each do |task| %>
      <li><%= task %></li>
    <% end %>
  </ul>
</body>
</html>