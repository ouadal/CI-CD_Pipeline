# My Todo List – DevOps Project

Application web de gestion de tâches construite avec **Ruby** et **Sinatra**, dotée d'un calendrier interactif, d'un historique par date et d'un design **glassmorphisme**, conteneurisée avec **Docker** et intégrée dans une pipeline **CI/CD GitLab**.

---

## Fonctionnalités

**Interface utilisateur**
- Design glassmorphisme avec effets de verre dépoli (`backdrop-filter: blur`)
- Dégradé violet élégant (`#667eea → #764ba2 → #f64f59`)
- Typographie moderne avec la police **Poppins** (Google Fonts)
- Animations fluides sur tous les éléments interactifs
- Responsive design adapté mobile

**Gestion des tâches**
- Ajout, suppression et complétion de tâches
- Sélecteur de priorité : Normal / Haute / Urgent (points colorés)
- Barre de progression dynamique (pourcentage de complétion)
- Effet barré et opacité réduite pour les tâches terminées

**Calendrier interactif**
- Navigation entre les mois via les flèches ‹ ›
- Clic sur un jour pour afficher les tâches de ce jour
- Indicateur visuel (point rose ●) sur les jours ayant des tâches
- Jour sélectionné mis en surbrillance, jour actuel signalé en jaune

**Historique**
- Page `/history` listant tous les jours passés avec leur taux de complétion
- Page détail `/history/:date` avec tâches séparées en *Complétées* ✅ et *Non complétées* ⏳
- Mini barre de progression par journée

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
│   └── app.rb              # Application Sinatra principale (vues ERB intégrées)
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
| `GET` | `/` | Affiche les tâches du jour (ou d'une date via `?date=YYYY-MM-DD`) |
| `POST` | `/add` | Ajoute une nouvelle tâche à une date donnée |
| `POST` | `/toggle/:id` | Coche / décoche une tâche |
| `POST` | `/delete/:id` | Supprime une tâche |
| `GET` | `/history` | Liste tous les jours passés avec statistiques |
| `GET` | `/history/:date` | Détail complet d'une journée passée |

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
| `docs/update-readme` | Mise à jour de la documentation |
| `fix/sinatra-puma` | Corrections et développement |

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
- Persistance des données (base de données)

---

## Auteurs

Projet réalisé dans le cadre d'un **Master 2 DevOps**.

- Priscille GOGOYI
- Jonas EDEY
- Ouadal ISSIFOU
- Joseph LODONOU