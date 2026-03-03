require "sinatra"
require "date"

set :bind, "0.0.0.0"
set :host_authorization, { permitted_hosts: [] }

tasks = []

helpers do
  def format_date(date_str)
    Date.parse(date_str).strftime("%d %B %Y")
  rescue
    date_str
  end
end

get "/" do
  today = Date.today.to_s
  @tasks = tasks.select { |t| t[:date] == today }
  @total = @tasks.length
  @completed = @tasks.count { |t| t[:completed] }
  @progress = @total > 0 ? (@completed.to_f / @total * 100).round : 0
  @today = today
  erb :index
end

get "/history" do
  @grouped = tasks.group_by { |t| t[:date] }
                  .sort_by { |d, _| d }
                  .reverse
                  .reject { |d, _| d == Date.today.to_s }
  erb :history
end

get "/history/:date" do
  @date = params[:date]
  @tasks = tasks.select { |t| t[:date] == @date }
  @total = @tasks.length
  @completed = @tasks.count { |t| t[:completed] }
  @progress = @total > 0 ? (@completed.to_f / @total * 100).round : 0
  erb :day_detail
end

post "/add" do
  priority = params[:priority] || "normal"
  date = params[:date] || Date.today.to_s
  tasks << {
    text: params[:task],
    priority: priority,
    completed: false,
    id: Time.now.to_i,
    date: date,
    created_at: Time.now
  }
  redirect "/"
end

post "/toggle/:id" do
  task = tasks.find { |t| t[:id] == params[:id].to_i }
  task[:completed] = !task[:completed] if task
  redirect back
end

post "/delete/:id" do
  tasks.reject! { |t| t[:id] == params[:id].to_i }
  redirect back
end

__END__

@@index
<!DOCTYPE html>
<html>
<head>
  <title>Todo App</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #f0f4f8; color: #2d3748; min-height: 100vh; }
    
    .topbar { background: #fff; border-bottom: 1px solid #e2e8f0; padding: 12px 24px; display: flex; align-items: center; justify-content: space-between; }
    .topbar h1 { font-size: 1.2rem; font-weight: 700; color: #4f46e5; }
    .topbar a { text-decoration: none; font-size: 0.9rem; color: #6366f1; background: #eef2ff; padding: 6px 14px; border-radius: 20px; font-weight: 500; transition: background 0.2s; }
    .topbar a:hover { background: #e0e7ff; }

    .container { max-width: 640px; margin: 32px auto; padding: 0 16px; }

    .date-label { font-size: 0.85rem; color: #94a3b8; text-align: center; margin-bottom: 8px; text-transform: uppercase; letter-spacing: 0.05em; }

    .progress-bar-container { background: #e2e8f0; border-radius: 8px; height: 8px; margin-bottom: 24px; overflow: hidden; }
    .progress-bar { background: linear-gradient(90deg, #6366f1, #8b5cf6); height: 100%; border-radius: 8px; transition: width 0.4s ease; }

    .stats { display: flex; gap: 12px; margin-bottom: 24px; }
    .stat { flex: 1; background: #fff; border-radius: 12px; padding: 14px; text-align: center; box-shadow: 0 1px 3px rgba(0,0,0,0.06); }
    .stat .num { font-size: 1.6rem; font-weight: 700; color: #4f46e5; }
    .stat .lbl { font-size: 0.75rem; color: #94a3b8; margin-top: 2px; }

    form.add-form { display: flex; gap: 8px; margin-bottom: 24px; }
    form.add-form input[type=text] { flex: 1; padding: 12px 16px; border: 2px solid #e2e8f0; border-radius: 12px; font-size: 0.95rem; outline: none; transition: border 0.2s; }
    form.add-form input[type=text]:focus { border-color: #6366f1; }
    form.add-form button { padding: 12px 20px; background: #6366f1; color: #fff; border: none; border-radius: 12px; font-size: 0.95rem; font-weight: 600; cursor: pointer; transition: background 0.2s; white-space: nowrap; }
    form.add-form button:hover { background: #4f46e5; }

    ul { list-style: none; display: flex; flex-direction: column; gap: 10px; }
    li { background: #fff; border-radius: 12px; padding: 14px 16px; display: flex; align-items: center; gap: 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.06); transition: opacity 0.2s; }
    li.completed { opacity: 0.55; }
    li.completed .task-text { text-decoration: line-through; color: #94a3b8; }

    .priority-badge { width: 10px; height: 10px; border-radius: 50%; flex-shrink: 0; }
    .priority-normal { background: #94a3b8; }
    .priority-high { background: #f59e0b; }
    .priority-urgent { background: #ef4444; }

    .task-content { flex: 1; }
    .task-text { font-size: 0.95rem; }

    .task-actions { display: flex; gap: 6px; }
    .action-btn { border: none; border-radius: 8px; padding: 6px 10px; cursor: pointer; font-size: 0.9rem; transition: background 0.2s; }
    .action-check { background: #ecfdf5; color: #10b981; }
    .action-check:hover { background: #d1fae5; }
    .action-delete { background: #fef2f2; color: #ef4444; }
    .action-delete:hover { background: #fee2e2; }

    .empty-state { text-align: center; padding: 40px 20px; color: #94a3b8; font-size: 0.95rem; background: #fff; border-radius: 12px; }

    /* History page */
    .history-list { display: flex; flex-direction: column; gap: 12px; }
    .history-card { background: #fff; border-radius: 12px; padding: 16px 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.06); display: flex; align-items: center; justify-content: space-between; text-decoration: none; color: inherit; transition: box-shadow 0.2s; }
    .history-card:hover { box-shadow: 0 4px 12px rgba(99,102,241,0.15); }
    .history-card .hdate { font-weight: 600; color: #2d3748; }
    .history-card .hstats { font-size: 0.85rem; color: #94a3b8; margin-top: 2px; }
    .history-card .hprogress { font-size: 1.1rem; font-weight: 700; color: #6366f1; }
    .back-link { display: inline-block; margin-bottom: 20px; text-decoration: none; color: #6366f1; font-size: 0.9rem; font-weight: 500; }
    .back-link:hover { text-decoration: underline; }
    .page-title { font-size: 1.4rem; font-weight: 700; margin-bottom: 20px; color: #2d3748; }
  </style>
</head>
<body>
  <div class="topbar">
    <h1>📋 Todo App</h1>
    <a href="/history">🕘 Historique</a>
  </div>

  <div class="container">
    <div class="date-label"><%= Date.today.strftime("%A %d %B %Y") %></div>

    <div class="progress-bar-container">
      <div class="progress-bar" style="width: <%= @progress %>%"></div>
    </div>

    <div class="stats">
      <div class="stat"><div class="num"><%= @total %></div><div class="lbl">Prévues</div></div>
      <div class="stat"><div class="num"><%= @completed %></div><div class="lbl">Complétées</div></div>
      <div class="stat"><div class="num"><%= @progress %>%</div><div class="lbl">Avancement</div></div>
    </div>

    <form action="/add" method="post" class="add-form">
      <input type="text" name="task" placeholder="Ajouter une tâche..." required>
      <input type="hidden" name="priority" value="normal">
      <input type="hidden" name="date" value="<%= Date.today.to_s %>">
      <button type="submit">✨ Ajouter</button>
    </form>

    <ul>
      <% if @tasks.empty? %>
        <div class="empty-state">Aucune tâche aujourd'hui. Ajoutez-en une !</div>
      <% else %>
        <% @tasks.each do |task| %>
          <li class="<%= task[:completed] ? 'completed' : '' %>">
            <span class="priority-badge priority-<%= task[:priority] %>"></span>
            <div class="task-content">
              <span class="task-text"><%= task[:text] %></span>
            </div>
            <div class="task-actions">
              <form action="/toggle/<%= task[:id] %>" method="post" style="display:inline">
                <button type="submit" class="action-btn action-check">✓</button>
              </form>
              <form action="/delete/<%= task[:id] %>" method="post" style="display:inline">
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

@@history
<!DOCTYPE html>
<html>
<head>
  <title>Historique</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #f0f4f8; color: #2d3748; min-height: 100vh; }
    .topbar { background: #fff; border-bottom: 1px solid #e2e8f0; padding: 12px 24px; display: flex; align-items: center; justify-content: space-between; }
    .topbar h1 { font-size: 1.2rem; font-weight: 700; color: #4f46e5; }
    .topbar a { text-decoration: none; font-size: 0.9rem; color: #6366f1; background: #eef2ff; padding: 6px 14px; border-radius: 20px; font-weight: 500; }
    .topbar a:hover { background: #e0e7ff; }
    .container { max-width: 640px; margin: 32px auto; padding: 0 16px; }
    .page-title { font-size: 1.4rem; font-weight: 700; margin-bottom: 20px; color: #2d3748; }
    .history-list { display: flex; flex-direction: column; gap: 12px; }
    .history-card { background: #fff; border-radius: 12px; padding: 16px 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.06); display: flex; align-items: center; justify-content: space-between; text-decoration: none; color: inherit; transition: box-shadow 0.2s; }
    .history-card:hover { box-shadow: 0 4px 12px rgba(99,102,241,0.15); }
    .hdate { font-weight: 600; color: #2d3748; }
    .hstats { font-size: 0.85rem; color: #94a3b8; margin-top: 4px; }
    .hprogress { font-size: 1.2rem; font-weight: 700; color: #6366f1; }
    .mini-bar-wrap { width: 100px; background: #e2e8f0; border-radius: 4px; height: 6px; margin-top: 6px; }
    .mini-bar { background: linear-gradient(90deg, #6366f1, #8b5cf6); height: 6px; border-radius: 4px; }
    .empty-state { text-align: center; padding: 40px; color: #94a3b8; background: #fff; border-radius: 12px; }
  </style>
</head>
<body>
  <div class="topbar">
    <h1>📋 Todo App</h1>
    <a href="/">← Aujourd'hui</a>
  </div>
  <div class="container">
    <div class="page-title">🕘 Historique</div>
    <% if @grouped.empty? %>
      <div class="empty-state">Aucun historique disponible pour l'instant.</div>
    <% else %>
      <div class="history-list">
        <% @grouped.each do |date, day_tasks| %>
          <% total = day_tasks.length %>
          <% done = day_tasks.count { |t| t[:completed] } %>
          <% pct = total > 0 ? (done.to_f / total * 100).round : 0 %>
          <a href="/history/<%= date %>" class="history-card">
            <div>
              <div class="hdate"><%= Date.parse(date).strftime("%A %d %B %Y").capitalize %></div>
              <div class="hstats"><%= done %> / <%= total %> tâches complétées</div>
              <div class="mini-bar-wrap"><div class="mini-bar" style="width:<%= pct %>%"></div></div>
            </div>
            <div class="hprogress"><%= pct %>%</div>
          </a>
        <% end %>
      </div>
    <% end %>
  </div>
</body>
</html>

@@day_detail
<!DOCTYPE html>
<html>
<head>
  <title>Détail du jour</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #f0f4f8; color: #2d3748; min-height: 100vh; }
    .topbar { background: #fff; border-bottom: 1px solid #e2e8f0; padding: 12px 24px; display: flex; align-items: center; justify-content: space-between; }
    .topbar h1 { font-size: 1.2rem; font-weight: 700; color: #4f46e5; }
    .topbar a { text-decoration: none; font-size: 0.9rem; color: #6366f1; background: #eef2ff; padding: 6px 14px; border-radius: 20px; font-weight: 500; }
    .topbar a:hover { background: #e0e7ff; }
    .container { max-width: 640px; margin: 32px auto; padding: 0 16px; }
    .page-title { font-size: 1.4rem; font-weight: 700; margin-bottom: 6px; }
    .subtitle { font-size: 0.9rem; color: #94a3b8; margin-bottom: 20px; }
    .progress-bar-container { background: #e2e8f0; border-radius: 8px; height: 8px; margin-bottom: 24px; overflow: hidden; }
    .progress-bar { background: linear-gradient(90deg, #6366f1, #8b5cf6); height: 100%; border-radius: 8px; }
    .stats { display: flex; gap: 12px; margin-bottom: 24px; }
    .stat { flex: 1; background: #fff; border-radius: 12px; padding: 14px; text-align: center; box-shadow: 0 1px 3px rgba(0,0,0,0.06); }
    .stat .num { font-size: 1.6rem; font-weight: 700; color: #4f46e5; }
    .stat .lbl { font-size: 0.75rem; color: #94a3b8; margin-top: 2px; }
    ul { list-style: none; display: flex; flex-direction: column; gap: 10px; }
    li { background: #fff; border-radius: 12px; padding: 14px 16px; display: flex; align-items: center; gap: 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.06); }
    li.completed { opacity: 0.55; }
    li.completed .task-text { text-decoration: line-through; color: #94a3b8; }
    .priority-badge { width: 10px; height: 10px; border-radius: 50%; flex-shrink: 0; }
    .priority-normal { background: #94a3b8; }
    .priority-high { background: #f59e0b; }
    .priority-urgent { background: #ef4444; }
    .task-text { font-size: 0.95rem; }
    .status-tag { margin-left: auto; font-size: 0.8rem; padding: 3px 10px; border-radius: 20px; font-weight: 600; }
    .tag-done { background: #ecfdf5; color: #10b981; }
    .tag-pending { background: #fef9c3; color: #ca8a04; }
    .section-label { font-size: 0.8rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: #94a3b8; margin: 20px 0 8px; }
  </style>
</head>
<body>
  <div class="topbar">
    <h1>📋 Todo App</h1>
    <a href="/history">← Historique</a>
  </div>
  <div class="container">
    <div class="page-title"><%= Date.parse(@date).strftime("%A %d %B %Y").capitalize %></div>
    <div class="subtitle"><%= @completed %> tâche(s) complétée(s) sur <%= @total %></div>

    <div class="progress-bar-container">
      <div class="progress-bar" style="width: <%= @progress %>%"></div>
    </div>

    <div class="stats">
      <div class="stat"><div class="num"><%= @total %></div><div class="lbl">Prévues</div></div>
      <div class="stat"><div class="num"><%= @completed %></div><div class="lbl">Complétées</div></div>
      <div class="stat"><div class="num"><%= @progress %>%</div><div class="lbl">Avancement</div></div>
    </div>

    <% done_tasks = @tasks.select { |t| t[:completed] } %>
    <% pending_tasks = @tasks.reject { |t| t[:completed] } %>

    <% unless done_tasks.empty? %>
      <div class="section-label">✅ Complétées</div>
      <ul>
        <% done_tasks.each do |task| %>
          <li class="completed">
            <span class="priority-badge priority-<%= task[:priority] %>"></span>
            <span class="task-text"><%= task[:text] %></span>
            <span class="status-tag tag-done">Fait</span>
          </li>
        <% end %>
      </ul>
    <% end %>

    <% unless pending_tasks.empty? %>
      <div class="section-label">⏳ Non complétées</div>
      <ul>
        <% pending_tasks.each do |task| %>
          <li>
            <span class="priority-badge priority-<%= task[:priority] %>"></span>
            <span class="task-text"><%= task[:text] %></span>
            <span class="status-tag tag-pending">Non fait</span>
          </li>
        <% end %>
      </ul>
    <% end %>

    <% if @tasks.empty? %>
      <div style="text-align:center;padding:40px;color:#94a3b8;background:#fff;border-radius:12px;">Aucune tâche ce jour-là.</div>
    <% end %>
  </div>
</body>
</html>