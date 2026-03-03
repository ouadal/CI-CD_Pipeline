require "sinatra"
require "date"

set :bind, "0.0.0.0"
set :host_authorization, { permitted_hosts: [] }

tasks = []

get "/" do
  today = Date.today.to_s
  @selected_date = params[:date] || today
  @tasks = tasks.select { |t| t[:date] == @selected_date }
  @total = @tasks.length
  @completed = @tasks.count { |t| t[:completed] }
  @progress = @total > 0 ? (@completed.to_f / @total * 100).round : 0
  @today = today
  @all_dates = tasks.map { |t| t[:date] }.uniq.sort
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
  redirect "/?date=#{date}"
end

post "/toggle/:id" do
  task = tasks.find { |t| t[:id] == params[:id].to_i }
  task[:completed] = !task[:completed] if task
  redirect back
end

post "/delete/:id" do
  date = params[:current_date] || Date.today.to_s
  tasks.reject! { |t| t[:id] == params[:id].to_i }
  redirect "/?date=#{date}"
end

__END__

@@index
<!DOCTYPE html>
<html lang="fr">
<head>
  <title>My Todo List</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@700;900&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">
  <style>
    :root {
      --ink: #1a1a2e; --ink-light: #4a4a6a; --paper: #faf9f6; --cream: #f2efe8;
      --accent: #e85d3a; --accent-soft: #fde8e3; --gold: #c9a84c;
      --done: #2d9e6b; --done-soft: #e3f5ec; --border: #e0ddd5;
      --shadow: 0 2px 12px rgba(26,26,46,0.08); --shadow-lg: 0 8px 32px rgba(26,26,46,0.14);
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: 'DM Sans', sans-serif; background: var(--paper); color: var(--ink); min-height: 100vh;
      background-image: radial-gradient(circle at 10% 20%, rgba(232,93,58,0.04) 0%, transparent 50%),
                        radial-gradient(circle at 90% 80%, rgba(201,168,76,0.05) 0%, transparent 50%);
    }
    .topbar { background: var(--ink); padding: 0 32px; display: flex; align-items: center; justify-content: space-between; height: 60px; position: sticky; top: 0; z-index: 100; box-shadow: 0 2px 20px rgba(26,26,46,0.3); }
    .topbar-brand { font-family: 'Playfair Display', serif; color: #fff; font-size: 1.3rem; letter-spacing: -0.01em; }
    .topbar-brand span { color: var(--accent); }
    .topbar-nav { display: flex; gap: 8px; }
    .topbar-nav a { text-decoration: none; color: rgba(255,255,255,0.7); font-size: 0.85rem; font-weight: 500; padding: 7px 16px; border-radius: 6px; border: 1px solid rgba(255,255,255,0.12); transition: all 0.2s; }
    .topbar-nav a:hover { background: rgba(255,255,255,0.1); color: #fff; }
    .layout { display: grid; grid-template-columns: 300px 1fr; gap: 28px; max-width: 1100px; margin: 0 auto; padding: 32px 24px; }
    .sidebar { display: flex; flex-direction: column; gap: 20px; }
    .calendar-card { background: #fff; border-radius: 16px; padding: 20px; box-shadow: var(--shadow); border: 1px solid var(--border); }
    .cal-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px; }
    .cal-month { font-family: 'Playfair Display', serif; font-size: 1rem; font-weight: 700; color: var(--ink); }
    .cal-nav { background: none; border: 1px solid var(--border); border-radius: 6px; width: 28px; height: 28px; cursor: pointer; color: var(--ink-light); font-size: 0.9rem; display: flex; align-items: center; justify-content: center; transition: all 0.15s; }
    .cal-nav:hover { background: var(--ink); color: #fff; border-color: var(--ink); }
    .cal-grid { display: grid; grid-template-columns: repeat(7, 1fr); gap: 3px; }
    .cal-dow { text-align: center; font-size: 0.68rem; font-weight: 600; color: var(--ink-light); padding: 4px 0 8px; text-transform: uppercase; letter-spacing: 0.04em; }
    .cal-day { aspect-ratio: 1; display: flex; align-items: center; justify-content: center; font-size: 0.82rem; border-radius: 8px; cursor: pointer; transition: all 0.15s; position: relative; color: var(--ink); font-weight: 400; border: none; background: none; width: 100%; }
    .cal-day:hover:not(.empty) { background: var(--cream); }
    .cal-day.today { font-weight: 700; color: var(--accent); }
    .cal-day.today::after { content: ''; position: absolute; bottom: 3px; left: 50%; transform: translateX(-50%); width: 4px; height: 4px; background: var(--accent); border-radius: 50%; }
    .cal-day.selected { background: var(--ink) !important; color: #fff !important; font-weight: 600; }
    .cal-day.has-tasks::before { content: ''; position: absolute; top: 3px; right: 3px; width: 5px; height: 5px; background: var(--gold); border-radius: 50%; }
    .cal-day.empty { cursor: default; }
    .stats-card { background: var(--ink); border-radius: 16px; padding: 20px; color: #fff; }
    .stats-card-title { font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.08em; color: rgba(255,255,255,0.45); margin-bottom: 14px; }
    .stats-row { display: flex; gap: 10px; }
    .stat-box { flex: 1; text-align: center; }
    .stat-num { font-family: 'Playfair Display', serif; font-size: 1.9rem; font-weight: 900; line-height: 1; }
    .stat-num.accent { color: var(--accent); } .stat-num.gold { color: var(--gold); }
    .stat-lbl { font-size: 0.68rem; color: rgba(255,255,255,0.4); margin-top: 3px; text-transform: uppercase; letter-spacing: 0.05em; }
    .progress-track { background: rgba(255,255,255,0.12); border-radius: 4px; height: 4px; overflow: hidden; margin-top: 16px; }
    .progress-fill { height: 100%; border-radius: 4px; background: linear-gradient(90deg, var(--accent), var(--gold)); transition: width 0.5s ease; }
    .main { display: flex; flex-direction: column; gap: 20px; }
    .date-hero { display: flex; align-items: center; gap: 16px; }
    .date-badge { background: var(--accent); color: #fff; border-radius: 12px; padding: 8px 14px; text-align: center; min-width: 56px; }
    .date-badge-day { font-family: 'Playfair Display', serif; font-size: 1.8rem; line-height: 1; font-weight: 900; }
    .date-badge-mon { font-size: 0.7rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; opacity: 0.85; }
    .date-info h2 { font-family: 'Playfair Display', serif; font-size: 1.4rem; color: var(--ink); }
    .date-info p { font-size: 0.82rem; color: var(--ink-light); margin-top: 2px; }
    .today-badge { margin-left: auto; background: var(--done-soft); color: var(--done); font-size: 0.75rem; font-weight: 600; padding: 4px 12px; border-radius: 20px; text-transform: uppercase; letter-spacing: 0.04em; }
    .add-card { background: #fff; border-radius: 16px; padding: 20px; box-shadow: var(--shadow); border: 1px solid var(--border); }
    .add-card-label { font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.08em; color: var(--ink-light); font-weight: 600; margin-bottom: 12px; }
    .add-row { display: flex; gap: 10px; align-items: center; }
    .add-row input[type=text] { flex: 1; padding: 11px 16px; border: 1.5px solid var(--border); border-radius: 10px; font-size: 0.92rem; font-family: 'DM Sans', sans-serif; color: var(--ink); background: var(--paper); outline: none; transition: border 0.2s; }
    .add-row input[type=text]:focus { border-color: var(--accent); background: #fff; }
    .priority-select { padding: 11px 12px; border: 1.5px solid var(--border); border-radius: 10px; font-size: 0.85rem; font-family: 'DM Sans', sans-serif; color: var(--ink); background: var(--paper); outline: none; cursor: pointer; }
    .add-btn { padding: 11px 22px; background: var(--accent); color: #fff; border: none; border-radius: 10px; font-size: 0.88rem; font-weight: 600; font-family: 'DM Sans', sans-serif; cursor: pointer; transition: all 0.2s; white-space: nowrap; }
    .add-btn:hover { background: #c94b2a; transform: translateY(-1px); box-shadow: 0 4px 12px rgba(232,93,58,0.3); }
    .tasks-card { background: #fff; border-radius: 16px; box-shadow: var(--shadow); border: 1px solid var(--border); overflow: hidden; }
    .tasks-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; }
    .tasks-header-title { font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.08em; color: var(--ink-light); font-weight: 600; }
    .tasks-count { background: var(--cream); color: var(--ink-light); font-size: 0.75rem; font-weight: 600; padding: 3px 10px; border-radius: 20px; }
    .task-item { display: flex; align-items: center; gap: 14px; padding: 14px 20px; border-bottom: 1px solid var(--border); transition: background 0.15s; }
    .task-item:last-child { border-bottom: none; }
    .task-item:hover { background: var(--paper); }
    .task-item.done { opacity: 0.5; }
    .task-item.done .task-text { text-decoration: line-through; color: var(--ink-light); }
    .priority-dot { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }
    .p-normal { background: #cbd5e1; } .p-high { background: var(--gold); } .p-urgent { background: var(--accent); }
    .task-text { flex: 1; font-size: 0.92rem; color: var(--ink); line-height: 1.4; }
    .task-btns { display: flex; gap: 6px; }
    .task-btn { border: none; border-radius: 7px; padding: 5px 10px; cursor: pointer; font-size: 0.82rem; font-weight: 600; transition: all 0.15s; }
    .btn-check { background: var(--done-soft); color: var(--done); }
    .btn-check:hover { background: var(--done); color: #fff; }
    .btn-del { background: var(--accent-soft); color: var(--accent); }
    .btn-del:hover { background: var(--accent); color: #fff; }
    .empty-state { padding: 48px 20px; text-align: center; color: var(--ink-light); }
    .empty-state .empty-icon { font-size: 2.5rem; margin-bottom: 12px; }
    .empty-state p { font-size: 0.9rem; }
    @media (max-width: 768px) { .layout { grid-template-columns: 1fr; } .topbar { padding: 0 16px; } }
  </style>
</head>
<body>

<div class="topbar">
  <div class="topbar-brand">My <span>Todo</span> List</div>
  <nav class="topbar-nav">
    <a href="/">Aujourd'hui</a>
    <a href="/history">Historique</a>
  </nav>
</div>

<div class="layout">
  <aside class="sidebar">

    <div class="calendar-card">
      <div class="cal-header">
        <button class="cal-nav" id="prevMonth">&#8249;</button>
        <div class="cal-month" id="calMonthLabel"></div>
        <button class="cal-nav" id="nextMonth">&#8250;</button>
      </div>
      <div class="cal-grid" id="calGrid"></div>
    </div>

    <div class="stats-card">
      <div class="stats-card-title">Ce jour — résumé</div>
      <div class="stats-row">
        <div class="stat-box">
          <div class="stat-num"><%= @total %></div>
          <div class="stat-lbl">Prévues</div>
        </div>
        <div class="stat-box">
          <div class="stat-num accent"><%= @completed %></div>
          <div class="stat-lbl">Faites</div>
        </div>
        <div class="stat-box">
          <div class="stat-num gold"><%= @progress %>%</div>
          <div class="stat-lbl">Taux</div>
        </div>
      </div>
      <div class="progress-track">
        <div class="progress-fill" style="width:<%= @progress %>%"></div>
      </div>
    </div>

  </aside>

  <main class="main">

    <div class="date-hero">
      <div class="date-badge">
        <div class="date-badge-day"><%= Date.parse(@selected_date).day %></div>
        <div class="date-badge-mon"><%= Date.parse(@selected_date).strftime("%b") %></div>
      </div>
      <div class="date-info">
        <h2><%= Date.parse(@selected_date).strftime("%A %d %B %Y").capitalize %></h2>
        <p><%= @total %> tâche(s) · <%= @completed %> complétée(s)</p>
      </div>
      <% if @selected_date == @today %>
        <span class="today-badge">Aujourd'hui</span>
      <% end %>
    </div>

    <div class="add-card">
      <div class="add-card-label">Nouvelle tâche</div>
      <form action="/add" method="post">
        <div class="add-row">
          <input type="text" name="task" placeholder="Que voulez-vous accomplir ?" required>
          <select name="priority" class="priority-select">
            <option value="normal">● Normal</option>
            <option value="high">● Haute</option>
            <option value="urgent">● Urgent</option>
          </select>
          <input type="hidden" name="date" value="<%= @selected_date %>">
          <button type="submit" class="add-btn">+ Ajouter</button>
        </div>
      </form>
    </div>

    <div class="tasks-card">
      <div class="tasks-header">
        <span class="tasks-header-title">Tâches du jour</span>
        <span class="tasks-count"><%= @tasks.count { |t| !t[:completed] } %> restante(s)</span>
      </div>
      <% if @tasks.empty? %>
        <div class="empty-state">
          <div class="empty-icon">📭</div>
          <p>Aucune tâche pour ce jour.<br>Ajoutez-en une ci-dessus !</p>
        </div>
      <% else %>
        <% @tasks.each do |task| %>
          <div class="task-item <%= task[:completed] ? 'done' : '' %>">
            <span class="priority-dot p-<%= task[:priority] %>"></span>
            <span class="task-text"><%= task[:text] %></span>
            <div class="task-btns">
              <form action="/toggle/<%= task[:id] %>" method="post" style="display:inline">
                <button type="submit" class="task-btn btn-check"><%= task[:completed] ? '↩' : '✓' %></button>
              </form>
              <form action="/delete/<%= task[:id] %>" method="post" style="display:inline">
                <input type="hidden" name="current_date" value="<%= @selected_date %>">
                <button type="submit" class="task-btn btn-del">✕</button>
              </form>
            </div>
          </div>
        <% end %>
      <% end %>
    </div>

  </main>
</div>

<script>
  const todayJs = new Date();
  const selectedDate = new Date('<%= @selected_date %>T12:00:00');
  const taskDates = <%= @all_dates.to_json %>;

  let viewYear = selectedDate.getFullYear();
  let viewMonth = selectedDate.getMonth();

  const MONTHS = ['Janvier','Février','Mars','Avril','Mai','Juin','Juillet','Août','Septembre','Octobre','Novembre','Décembre'];
  const DAYS = ['Lu','Ma','Me','Je','Ve','Sa','Di'];

  function pad(n) { return String(n).padStart(2,'0'); }
  function toStr(y,m,d) { return `${y}-${pad(m+1)}-${pad(d)}`; }

  function renderCalendar() {
    document.getElementById('calMonthLabel').textContent = `${MONTHS[viewMonth]} ${viewYear}`;
    const grid = document.getElementById('calGrid');
    grid.innerHTML = '';

    DAYS.forEach(d => {
      const el = document.createElement('div');
      el.className = 'cal-dow';
      el.textContent = d;
      grid.appendChild(el);
    });

    let startDow = new Date(viewYear, viewMonth, 1).getDay();
    startDow = startDow === 0 ? 6 : startDow - 1;

    for (let i = 0; i < startDow; i++) {
      const empty = document.createElement('button');
      empty.className = 'cal-day empty';
      grid.appendChild(empty);
    }

    const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
    const todayStr = toStr(todayJs.getFullYear(), todayJs.getMonth(), todayJs.getDate());
    const selStr = toStr(selectedDate.getFullYear(), selectedDate.getMonth(), selectedDate.getDate());

    for (let d = 1; d <= daysInMonth; d++) {
      const btn = document.createElement('button');
      btn.className = 'cal-day';
      btn.textContent = d;
      const ds = toStr(viewYear, viewMonth, d);
      if (ds === todayStr) btn.classList.add('today');
      if (ds === selStr) btn.classList.add('selected');
      if (taskDates.includes(ds)) btn.classList.add('has-tasks');
      btn.addEventListener('click', () => { window.location = `/?date=${ds}`; });
      grid.appendChild(btn);
    }
  }

  document.getElementById('prevMonth').addEventListener('click', () => {
    viewMonth--; if (viewMonth < 0) { viewMonth = 11; viewYear--; } renderCalendar();
  });
  document.getElementById('nextMonth').addEventListener('click', () => {
    viewMonth++; if (viewMonth > 11) { viewMonth = 0; viewYear++; } renderCalendar();
  });

  renderCalendar();
</script>
</body>
</html>

@@history
<!DOCTYPE html>
<html lang="fr">
<head>
  <title>Historique — My Todo List</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@700;900&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">
  <style>
    :root { --ink:#1a1a2e; --ink-light:#4a4a6a; --paper:#faf9f6; --accent:#e85d3a; --gold:#c9a84c; --done:#2d9e6b; --done-soft:#e3f5ec; --border:#e0ddd5; --shadow:0 2px 12px rgba(26,26,46,0.08); --shadow-lg:0 8px 32px rgba(26,26,46,0.14); }
    * { box-sizing:border-box; margin:0; padding:0; }
    body { font-family:'DM Sans',sans-serif; background:var(--paper); color:var(--ink); min-height:100vh; }
    .topbar { background:var(--ink); padding:0 32px; display:flex; align-items:center; justify-content:space-between; height:60px; }
    .topbar-brand { font-family:'Playfair Display',serif; color:#fff; font-size:1.3rem; }
    .topbar-brand span { color:var(--accent); }
    .topbar-nav a { text-decoration:none; color:rgba(255,255,255,0.7); font-size:0.85rem; font-weight:500; padding:7px 16px; border-radius:6px; border:1px solid rgba(255,255,255,0.12); transition:all 0.2s; }
    .topbar-nav a:hover { background:rgba(255,255,255,0.1); color:#fff; }
    .page-wrap { max-width:760px; margin:0 auto; padding:40px 24px; }
    .page-heading { font-family:'Playfair Display',serif; font-size:2.2rem; color:var(--ink); margin-bottom:6px; }
    .page-sub { color:var(--ink-light); font-size:0.88rem; margin-bottom:32px; }
    .hist-grid { display:flex; flex-direction:column; gap:10px; }
    .hist-card { background:#fff; border-radius:14px; padding:18px 22px; box-shadow:var(--shadow); border:1px solid var(--border); display:flex; align-items:center; justify-content:space-between; text-decoration:none; color:inherit; transition:all 0.2s; }
    .hist-card:hover { box-shadow:var(--shadow-lg); transform:translateY(-2px); }
    .hist-date { font-family:'Playfair Display',serif; font-size:1.05rem; font-weight:700; }
    .hist-meta { font-size:0.8rem; color:var(--ink-light); margin-top:4px; }
    .hist-right { display:flex; align-items:center; gap:14px; }
    .hist-pct { font-family:'Playfair Display',serif; font-size:1.5rem; font-weight:900; color:var(--accent); }
    .mini-track { width:80px; background:var(--border); border-radius:3px; height:5px; }
    .mini-fill { height:5px; border-radius:3px; background:linear-gradient(90deg,var(--accent),var(--gold)); }
    .empty-state { text-align:center; padding:60px 20px; color:var(--ink-light); background:#fff; border-radius:16px; }
    .empty-state .icon { font-size:3rem; margin-bottom:12px; }
  </style>
</head>
<body>
<div class="topbar">
  <div class="topbar-brand">My <span>Todo</span> List</div>
  <nav class="topbar-nav"><a href="/">← Retour</a></nav>
</div>
<div class="page-wrap">
  <h1 class="page-heading">Historique</h1>
  <p class="page-sub">Consultez vos journées passées et suivez votre progression.</p>
  <% if @grouped.empty? %>
    <div class="empty-state"><div class="icon">📅</div><p>Aucun historique disponible pour l'instant.</p></div>
  <% else %>
    <div class="hist-grid">
      <% @grouped.each do |date, day_tasks| %>
        <% total = day_tasks.length; done = day_tasks.count { |t| t[:completed] }; pct = total > 0 ? (done.to_f/total*100).round : 0 %>
        <a href="/history/<%= date %>" class="hist-card">
          <div>
            <div class="hist-date"><%= Date.parse(date).strftime("%A %d %B %Y").capitalize %></div>
            <div class="hist-meta"><%= done %> / <%= total %> tâches complétées</div>
          </div>
          <div class="hist-right">
            <div class="mini-track"><div class="mini-fill" style="width:<%= pct %>%"></div></div>
            <div class="hist-pct"><%= pct %>%</div>
          </div>
        </a>
      <% end %>
    </div>
  <% end %>
</div>
</body>
</html>

@@day_detail
<!DOCTYPE html>
<html lang="fr">
<head>
  <title>Détail — My Todo List</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@700;900&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">
  <style>
    :root { --ink:#1a1a2e; --ink-light:#4a4a6a; --paper:#faf9f6; --accent:#e85d3a; --gold:#c9a84c; --done:#2d9e6b; --done-soft:#e3f5ec; --accent-soft:#fde8e3; --border:#e0ddd5; --shadow:0 2px 12px rgba(26,26,46,0.08); }
    * { box-sizing:border-box; margin:0; padding:0; }
    body { font-family:'DM Sans',sans-serif; background:var(--paper); color:var(--ink); min-height:100vh; }
    .topbar { background:var(--ink); padding:0 32px; display:flex; align-items:center; justify-content:space-between; height:60px; }
    .topbar-brand { font-family:'Playfair Display',serif; color:#fff; font-size:1.3rem; }
    .topbar-brand span { color:var(--accent); }
    .topbar-nav a { text-decoration:none; color:rgba(255,255,255,0.7); font-size:0.85rem; font-weight:500; padding:7px 16px; border-radius:6px; border:1px solid rgba(255,255,255,0.12); }
    .topbar-nav a:hover { background:rgba(255,255,255,0.1); color:#fff; }
    .page-wrap { max-width:760px; margin:0 auto; padding:40px 24px; }
    .date-hero { display:flex; align-items:center; gap:16px; margin-bottom:28px; }
    .date-badge { background:var(--accent); color:#fff; border-radius:12px; padding:10px 16px; text-align:center; min-width:60px; }
    .date-badge-day { font-family:'Playfair Display',serif; font-size:2rem; line-height:1; font-weight:900; }
    .date-badge-mon { font-size:0.72rem; font-weight:600; text-transform:uppercase; letter-spacing:0.05em; }
    .date-info h2 { font-family:'Playfair Display',serif; font-size:1.6rem; }
    .date-info p { font-size:0.84rem; color:var(--ink-light); margin-top:4px; }
    .stats-row { display:flex; gap:12px; margin-bottom:28px; }
    .stat-card { flex:1; background:#fff; border-radius:12px; padding:16px; text-align:center; box-shadow:var(--shadow); border:1px solid var(--border); }
    .stat-card .n { font-family:'Playfair Display',serif; font-size:1.8rem; font-weight:900; }
    .stat-card .l { font-size:0.72rem; text-transform:uppercase; letter-spacing:0.06em; color:var(--ink-light); margin-top:2px; }
    .progress-track { background:var(--border); border-radius:4px; height:6px; margin-bottom:28px; overflow:hidden; }
    .progress-fill { height:6px; border-radius:4px; background:linear-gradient(90deg,var(--accent),var(--gold)); }
    .section-label { font-size:0.72rem; text-transform:uppercase; letter-spacing:0.08em; font-weight:600; color:var(--ink-light); margin-bottom:10px; }
    .tasks-block { display:flex; flex-direction:column; gap:8px; margin-bottom:24px; }
    .task-item { background:#fff; border-radius:12px; padding:14px 18px; display:flex; align-items:center; gap:12px; box-shadow:var(--shadow); border:1px solid var(--border); }
    .task-item.done { opacity:0.5; }
    .task-item.done .task-text { text-decoration:line-through; }
    .priority-dot { width:8px; height:8px; border-radius:50%; flex-shrink:0; }
    .p-normal { background:#cbd5e1; } .p-high { background:var(--gold); } .p-urgent { background:var(--accent); }
    .task-text { flex:1; font-size:0.92rem; }
    .status-tag { font-size:0.75rem; font-weight:600; padding:3px 12px; border-radius:20px; }
    .tag-done { background:var(--done-soft); color:var(--done); }
    .tag-pending { background:var(--accent-soft); color:var(--accent); }
  </style>
</head>
<body>
<div class="topbar">
  <div class="topbar-brand">My <span>Todo</span> List</div>
  <nav class="topbar-nav"><a href="/history">← Historique</a></nav>
</div>
<div class="page-wrap">
  <div class="date-hero">
    <div class="date-badge">
      <div class="date-badge-day"><%= Date.parse(@date).day %></div>
      <div class="date-badge-mon"><%= Date.parse(@date).strftime("%b") %></div>
    </div>
    <div class="date-info">
      <h2><%= Date.parse(@date).strftime("%A %d %B %Y").capitalize %></h2>
      <p><%= @completed %> / <%= @total %> tâches complétées</p>
    </div>
  </div>
  <div class="stats-row">
    <div class="stat-card"><div class="n"><%= @total %></div><div class="l">Prévues</div></div>
    <div class="stat-card"><div class="n" style="color:var(--done)"><%= @completed %></div><div class="l">Faites</div></div>
    <div class="stat-card"><div class="n" style="color:var(--accent)"><%= @progress %>%</div><div class="l">Taux</div></div>
  </div>
  <div class="progress-track"><div class="progress-fill" style="width:<%= @progress %>%"></div></div>
  <% done_tasks = @tasks.select { |t| t[:completed] }; pending_tasks = @tasks.reject { |t| t[:completed] } %>
  <% unless done_tasks.empty? %>
    <div class="section-label">✅ Complétées</div>
    <div class="tasks-block">
      <% done_tasks.each do |task| %>
        <div class="task-item done">
          <span class="priority-dot p-<%= task[:priority] %>"></span>
          <span class="task-text"><%= task[:text] %></span>
          <span class="status-tag tag-done">Fait</span>
        </div>
      <% end %>
    </div>
  <% end %>
  <% unless pending_tasks.empty? %>
    <div class="section-label">⏳ Non complétées</div>
    <div class="tasks-block">
      <% pending_tasks.each do |task| %>
        <div class="task-item">
          <span class="priority-dot p-<%= task[:priority] %>"></span>
          <span class="task-text"><%= task[:text] %></span>
          <span class="status-tag tag-pending">Non fait</span>
        </div>
      <% end %>
    </div>
  <% end %>
  <% if @tasks.empty? %>
    <div style="text-align:center;padding:48px;color:var(--ink-light);background:#fff;border-radius:16px;">Aucune tâche ce jour-là.</div>
  <% end %>
</div>
</body>
</html>