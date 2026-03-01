# Todo App – DevOps Project

Application web de gestion de tâches construite avec **Ruby** et **Sinatra**, dotée d'un design **glassmorphisme** moderne, conteneurisée avec **Docker** et intégrée dans une pipeline **CI/CD GitLab**.

---

## Fonctionnalités

**Interface utilisateur**
- Design glassmorphisme avec effets de verre dépoli (`backdrop-filter: blur`)
- Dégradé violet élégant (`#667eea → #764ba2`)
- Typographie moderne avec la police **Poppins** (Google Fonts)
- Animations fluides sur tous les éléments interactifs
- Responsive design adapté mobile

**Gestion des tâches**
- Ajout, suppression et complétion de tâches
- Badges de priorité colorés (🔴 Urgent / 🔵 Normal)
- Barre de progression dynamique (pourcentage de complétion)
- Effet barré et opacité réduite pour les tâches terminées

---

## Technologies

| Technologie | Rôle |
|-------------|------|
| Ruby 3.2 | Langage principal |
| Sinatra 4.2.1 | Framework web |
| Puma 7.2.0 | Serveur HTTP |
| RSpec | Tests automatisés |
| Docker | Conteneurisation |
| GitLab CI/CD | Pipeline d'intégration continue |

---

## Structure du projet

```
group_project/
├── app/
│   └── app.rb              # Application Sinatra principale
├── public/
│   └── style.css           # Styles CSS (glassmorphisme)
├── spec/
│   └── app_spec.rb         # Tests RSpec
├── Dockerfile              # Configuration Docker
├── Gemfile                 # Dépendances Ruby
├── Gemfile.lock
├── .gitlab-ci.yml          # Pipeline CI/CD GitLab
└── README.md
```

---

## Installation

### Option 1 – Docker (recommandé)

```bash
# Construire l'image
docker build -t todo-app .

# Lancer le conteneur
docker run -p 4567:4567 todo-app
```

### Option 2 – Installation locale

```bash
# Cloner le projet
git clone <repository_url>
cd group_project

# Installer les dépendances
gem install bundler
bundle install

# Lancer l'application
ruby app/app.rb
```

L'application est accessible sur : **http://localhost:4567**

---

## Tests

```bash
bundle exec rspec
```

Résultat attendu :

```
1 example, 0 failures
```

---

## Routes API

| Méthode | Route | Description |
|---------|-------|-------------|
| `GET` | `/` | Affiche la liste des tâches |
| `POST` | `/add` | Ajoute une nouvelle tâche |
| `POST` | `/toggle/:id` | Coche / décoche une tâche |
| `POST` | `/delete/:id` | Supprime une tâche |

---

## Pipeline CI/CD

La pipeline GitLab comprend deux stages :

**Stage `test`** — Installation des dépendances + exécution des tests RSpec

**Stage `build`** — Construction de l'image Docker

Cette pipeline garantit la validation automatique du code, l'intégrité des tests et la reproductibilité via Docker.

---

## Gestion des branches

| Branche | Rôle |
|---------|------|
| `main` | Branche stable |
| `fix/sinatra-puma` | Branche de développement |

Les modifications sont intégrées dans `main` via **Merge Request**.

---

## Contribution

1. Forker le projet
2. Créer une branche pour votre feature (`git checkout -b feature/ma-feature`)
3. Commiter vos changements (`git commit -m 'Ajouter ma feature'`)
4. Pusher la branche (`git push origin feature/ma-feature`)
5. Ouvrir une **Merge Request**

---

## Améliorations futures

- Scan de vulnérabilités (Trivy)
- Déploiement automatique
- Publication dans un Container Registry
- Dashboard de monitoring

---

## Auteurs

Projet réalisé dans le cadre d'un **Master 2 DevOps**.

- Priscille GOGOYI
- Jonas EDEY
- Ouadal ISSIFOU
- Joseph LODONOU