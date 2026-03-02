# Todo App – DevOps Project

Application web de gestion de tâches construite avec **Ruby** et **Sinatra**, dotée d'un design **glassmorphisme** moderne, conteneurisée avec **Docker** et intégrée dans une pipeline **CI/CD GitLab**.

<<<<<<< README.md
##  Fonctionnalités
=======
---
>>>>>>> README.md

## Fonctionnalités

**Interface utilisateur**
- Design glassmorphisme avec effets de verre dépoli (`backdrop-filter: blur`)
- Dégradé violet élégant (`#667eea → #764ba2`)
- Typographie moderne avec la police **Poppins** (Google Fonts)
- Animations fluides sur tous les éléments interactifs
- Responsive design adapté mobile

**Gestion des tâches**
- Ajout, suppression et complétion de tâches
- Badges de priorité colorés (Urgent / Normal)
- Barre de progression dynamique (pourcentage de complétion)
- Effet barré et opacité réduite pour les tâches terminées

<<<<<<< README.md
##  Technologies Utilisées
=======
---
>>>>>>> README.md

## Technologies

<<<<<<< README.md
##  Installation et Lancement
=======
| Technologie | Rôle |
|-------------|------|
| Ruby 3.2 | Langage principal |
| Sinatra 4.2.1 | Framework web |
| Puma 7.2.0 | Serveur HTTP |
| RSpec | Tests automatisés |
| Docker | Conteneurisation |
| GitLab CI/CD | Pipeline d'intégration continue |
>>>>>>> README.md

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

<<<<<<< README.md
##  Structure du Projet
=======
L'application est accessible sur : **http://localhost:4567**
>>>>>>> README.md

---

## Tests

```bash
bundle exec rspec
```

<<<<<<< README.md
##  Modifications Apportées

### 1. Design Glassmorphisme
- Fond semi-transparent avec `rgba(255, 255, 255, 0.1)`
- Effet de flou avec `backdrop-filter: blur(15px)`
- Bordures fines `1px solid rgba(255, 255, 255, 0.2)`
- Ombres portées pour la profondeur

### 2. Séparation CSS
- Extraction du CSS inline vers `public/style.css`
- Organisation modulaire du code
- Meilleure maintenabilité

### 3. Typographie Professionnelle
- Import de la police Poppins (Google Fonts)
- Titre en bold (font-weight: 700)
- Textes en regular (font-weight: 400)
- Espacement et lettrage optimisés

### 4. Interactivité Avancée
- Input avec border-radius augmenté (16px)
- Halo violet au focus : `box-shadow: 0 0 15px rgba(138, 43, 226, 0.6)`
- Bouton avec dégradé violet électrique
- Actions qui apparaissent au survol des tâches

### 5. Système de Priorités
- Badges colorés sur chaque tâche
- Rouge (#ff4757) pour urgent
- Bleu (#5352ed) pour normal
- Effet de glow avec box-shadow

### 6. Barre de Progression
- Indicateur visuel en haut de la carte
- Calcul automatique du pourcentage de complétion
- Animation fluide avec transition CSS
- Couleur verte avec effet lumineux

### 7. Gestion des États
- Tâches complétées avec effet barré (line-through)
- Opacité réduite pour les tâches terminées
- Animations de slide-in pour les nouvelles tâches
- Effets de hover avec translation et ombre

### 8. Responsive Design
- Adaptation mobile avec media queries
- Formulaire en colonne sur petits écrans
- Padding ajusté pour mobile
- Taille de police responsive

##  Dépendances

```ruby
gem 'sinatra'    # Framework web minimaliste
gem 'rspec'      # Tests unitaires
gem 'rack-test'  # Tests d'intégration
gem 'rackup'     # Serveur Rack
gem 'puma'       # Serveur HTTP performant
```

##  Palette de Couleurs
=======
Résultat attendu :

```
1 example, 0 failures
```

---
>>>>>>> README.md

## Routes API

<<<<<<< README.md
##  Routes API
=======
| Méthode | Route | Description |
|---------|-------|-------------|
| `GET` | `/` | Affiche la liste des tâches |
| `POST` | `/add` | Ajoute une nouvelle tâche |
| `POST` | `/toggle/:id` | Coche / décoche une tâche |
| `POST` | `/delete/:id` | Supprime une tâche |
>>>>>>> README.md

---

<<<<<<< README.md


=======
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
>>>>>>> README.md
