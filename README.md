# Todo App – DevOps Project

## Description

Application web simple développée avec **Ruby** et **Sinatra**, conteneurisée avec **Docker** et intégrée dans une pipeline **CI/CD GitLab**.

**Objectifs DevOps couverts :**
- Gestion de versions avec Git
- Travail par branches et Merge Requests
- Tests automatisés avec RSpec
- Conteneurisation Docker
- Intégration Continue (CI)

---

## Technologies

| Technologie | Rôle |
|-------------|------|
| Ruby 3.2 | Langage principal |
| Sinatra | Framework web |
| RSpec | Tests automatisés |
| Docker | Conteneurisation |
| GitLab CI/CD | Pipeline d'intégration continue |

---

## Structure du projet

```
.
├── app/
│   └── app.rb
├── spec/
│   └── app_spec.rb
├── Dockerfile
├── Gemfile
├── Gemfile.lock
└── .gitlab-ci.yml
```

---

## Installation en local

### 1. Cloner le projet

```bash
git clone <repository_url>
cd group_project
```

### 2. Installer les dépendances

```bash
bundle install
```

### 3. Lancer l'application

```bash
ruby app/app.rb
```

L'application est accessible sur : **http://localhost:4567**

---

## Tests

Les tests sont écrits avec **RSpec** :

```bash
bundle exec rspec
```

Résultat attendu :

```
1 example, 0 failures
```

---

## Docker

### Construire l'image

```bash
docker build -t todo-app .
```

### Lancer le conteneur

```bash
docker run -p 4567:4567 todo-app
```

L'application est accessible sur : **http://localhost:4567**

---

## Pipeline CI/CD

La pipeline GitLab comprend deux stages :

**Stage `test`**
- Installation des dépendances
- Exécution des tests RSpec

**Stage `build`**
- Construction de l'image Docker

Cette pipeline garantit la validation automatique du code, l'intégrité des tests et la reproductibilité via Docker.

---

## Gestion des branches

| Branche | Rôle |
|---------|------|
| `main` | Branche stable |
| `fix/sinatra-puma` | Branche de développement |

Les modifications sont intégrées dans `main` via **Merge Request**.

---

## Améliorations futures

- Scan de vulnérabilités (Trivy)
- Déploiement automatique
- Publication dans un Container Registry
- Dashboard de monitoring

---

## Auteur

Projet réalisé dans le cadre d'un **Master 2 DevOps**.