require "sinatra"

set :bind, "0.0.0.0"
set :host_authorization, { permitted_hosts: [] }

tasks = []

get "/" do
  @tasks = tasks
  @total = tasks.length
  @completed = tasks.count { |t| t[:completed] }
  @progress = @total > 0 ? (@completed.to_f / @total * 100).round : 0
  erb :index
end

post "/add" do
  priority = params[:priority] || "normal"
  tasks << { text: params[:task], priority: priority, completed: false, id: Time.now.to_i }
  redirect "/"
end

post "/toggle/:id" do
  task = tasks.find { |t| t[:id] == params[:id].to_i }
  task[:completed] = !task[:completed] if task
  redirect "/"
end

post "/delete/:id" do
  tasks.reject! { |t| t[:id] == params[:id].to_i }
  redirect "/"
end

__END__

@@index
<!DOCTYPE html>
<html>
<head>
  <title>Todo App</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="/style.css">
</head>
<body>
  <div class="container">
    <div class="progress-bar-container">
      <div class="progress-bar" style="width: <%= @progress %>%"></div>
    </div>
    
    <h1>My Todo List</h1>

    <form action="/add" method="post">
      <input type="text" name="task" placeholder="Add a new task..." required>
      <input type="hidden" name="priority" value="normal">
      <button type="submit">✨ Add</button>
    </form>

    <ul>
      <% if @tasks.empty? %>
        <div class="empty-state">No tasks yet. Add one to get started!</div>
      <% else %>
        <% @tasks.each do |task| %>
          <li class="<%= task[:completed] ? 'completed' : '' %>">
            <span class="priority-badge priority-<%= task[:priority] %>"></span>
            <div class="task-content">
              <span class="task-text"><%= task[:text] %></span>
            </div>
            <div class="task-actions">
              <form action="/toggle/<%= task[:id] %>" method="post" style="display: inline;">
                <button type="submit" class="action-btn action-check">✓</button>
              </form>
              <form action="/delete/<%= task[:id] %>" method="post" style="display: inline;">
                <button type="submit" class="action-btn action-delete">🗑</button>
              </form>
            </div>
          </li>
        <% end %>
      <% end %>
    </ul>
  </div>
</body>
</html>