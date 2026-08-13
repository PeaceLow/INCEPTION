This project has been created as part of the 42 curriculum by *avauclai*.

# Inception — Infrastructure Docker (42)

Un projet d'infrastructure multi-conteneurs réalisé dans le cadre du cursus 42.

## Description

Inception déploie une petite architecture web virtualisée sur une VM Debian à l'aide de Docker et Docker Compose. L'objectif est d'apprendre la gestion d'infrastructures (réseau interne, volumes, secrets, TLS) avec des conteneurs isolés.

## Architecture

- **NGINX** — Point d'entrée unique, écoute uniquement sur le port 443 (TLSv1.2/1.3).
- **WordPress + PHP-FPM** — Application web exécutant PHP-FPM sur le port interne 9000.
- **MariaDB** — Base de données MySQL/MariaDB sur le port interne 3306.

Les services communiquent via un réseau Docker bridge privé (inception_network). Seuls les ports explicitement publiés sont accessibles depuis l'hôte.

## Technologies

- Docker Engine
- Docker Compose (plugin)
- NGINX, PHP-FPM, MariaDB, WordPress

## Prérequis

- Avoir Docker Engine et Docker Compose installés sur la VM Debian.
- Ajouter la redirection du domaine local dans `/etc/hosts` :

```
127.0.0.1 avauclai.42.fr
```

## Démarrage rapide

Depuis la racine du dépôt, lancez :

```bash
make
```

Cette commande : crée les dossiers de données hôtes, initialise les secrets locaux si nécessaire, construit les images Docker personnalisées (sans tag `latest`) et démarre les conteneurs en arrière-plan.

Commandes utiles :

```bash
make stop      # Arrête les services
make start     # Démarre les services arrêtés
make status    # Vérifie l'état des conteneurs
make down      # Supprime le réseau et les conteneurs
make fclean    # Réinitialisation complète (supprime images, volumes hôtes, etc.)
```

## Structure du dépôt

- `srcs/` — fichiers de configuration et Dockerfiles pour chaque service
	- `docker-compose.yml`
	- `requirements/` — dossiers contenant les Dockerfiles et scripts d'initialisation

## Sécurité et bonnes pratiques

- Les secrets sensibles doivent être gérés via Docker Secrets plutôt que par des variables d'environnement.
- NGINX est configuré pour forcer TLS moderne (TLSv1.2/1.3) et ne doit publier que le port 443.
- Les volumes Docker nommés sont utilisés pour la persistance ; certaines liaisons hôtes peuvent pointer vers `/home/avauclai/data/` conformément au sujet.

## Références

- Documentation Docker
- Spécification Docker Compose
- Guides NGINX / TLS
- MariaDB Knowledge Base
- WP-CLI

## Déclaration d'assistance IA

Des outils d'assistance IA ont été utilisés pour accélérer la rédaction et le dépannage. Toutes les modifications et configurations ont été revues et testées manuellement.

---

Auteur : avauclai
