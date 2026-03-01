# Todo App - Application de Gestion de Tâches

Une application web moderne de gestion de tâches (Todo List) construite avec Ruby Sinatra et un design glassmorphisme professionnel.

## 🎨 Fonctionnalités

### Interface Utilisateur
- **Design Glassmorphisme** : Interface moderne avec effets de verre dépoli (backdrop-filter blur)
- **Dégradé Violet** : Arrière-plan avec gradient élégant (#667eea → #764ba2)
- **Typographie Moderne** : Police Poppins de Google Fonts avec différentes graisses
- **Animations Fluides** : Transitions et animations sur tous les éléments interactifs

### Gestion des Tâches
- **Ajout de Tâches** : Formulaire avec input stylisé et bouton avec dégradé
- **Badges de Priorité** : Pastilles colorées (Rouge = Urgent, Bleu = Normal)
- **Actions au Survol** : Boutons d'action qui apparaissent uniquement au hover
  - ✓ Cocher/Décocher une tâche (avec effet barré)
  - 🗑 Supprimer une tâche
- **Barre de Progression** : Indicateur visuel en haut de la carte qui se remplit automatiquement selon le pourcentage de tâches complétées

### Effets Visuels
- **Bordures Fines** : Bordures blanches avec opacité 0.2 pour simuler le reflet du verre
- **Flou Augmenté** : backdrop-filter: blur(15px) sur le conteneur principal
- **Ombres Portées** : Effets d'ombre au survol des éléments
- **Halo au Focus** : Effet de glow violet sur l'input lors du focus
- **Espacement Généreux** : Padding de 50px pour un design aéré

## 🚀 Technologies Utilisées

- **Backend** : Ruby 3.2 + Sinatra 4.2.1
- **Serveur** : Puma 7.2.0
- **Frontend** : HTML5 + CSS3 (Glassmorphisme)
- **Conteneurisation** : Docker
- **Typographie** : Google Fonts (Poppins)

## 📦 Installation et Lancement

### Option 1 : Avec Docker (Recommandé)

```bash
# Construire l'image Docker
docker build -t todo-app .

# Lancer l'application
docker run -p 4567:4567 todo-app
```

L'application sera accessible sur **http://localhost:4567**

### Option 2 : Installation Locale

```bash
# Installer les dépendances
gem install bundler
bundle install

# Lancer l'application
ruby app.rb
```

## 📁 Structure du Projet

```
group_project/
├── app.rb              # Application Sinatra principale
├── public/
│   └── style.css       # Styles CSS avec glassmorphisme
├── Gemfile             # Dépendances Ruby
├── Dockerfile          # Configuration Docker
├── .gitlab-ci.yml      # Pipeline CI/CD GitLab
└── README.md           # Documentation
```

## 🎯 Modifications Apportées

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

## 🛠 Dépendances

```ruby
gem 'sinatra'    # Framework web minimaliste
gem 'rspec'      # Tests unitaires
gem 'rack-test'  # Tests d'intégration
gem 'rackup'     # Serveur Rack
gem 'puma'       # Serveur HTTP performant
```

## 🎨 Palette de Couleurs

- **Fond Principal** : Dégradé #667eea → #764ba2
- **Glassmorphisme** : rgba(255, 255, 255, 0.1-0.25)
- **Texte** : #ffffff (blanc pur) et #f0f0f0 (gris clair)
- **Priorité Urgente** : #ff4757 (rouge)
- **Priorité Normale** : #5352ed (bleu)
- **Progression** : #4cd137 (vert)
- **Focus** : rgba(138, 43, 226, 0.6) (violet)

## 📝 Routes API

- `GET /` : Affiche la liste des tâches
- `POST /add` : Ajoute une nouvelle tâche
- `POST /toggle/:id` : Coche/Décoche une tâche
- `POST /delete/:id` : Supprime une tâche

## 🌟 Fonctionnalités Futures

- Édition de tâches existantes
- Filtres (Toutes / Actives / Complétées)
- Persistance des données (base de données)
- Drag & drop pour réorganiser
- Dates d'échéance
- Catégories personnalisées
- Mode sombre/clair

## 📄 Licence

Projet éducatif - Libre d'utilisation

## 👥 Auteurs

Projet développé avec Kiro AI
