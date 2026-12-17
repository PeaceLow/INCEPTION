This project has been created as part of the 42 curriculum by *avauclai*.

# DOCUMENTATION DÉVELOPPEUR — Inception (tech)

Guide technique destiné aux contributeurs et évaluateurs : construction, configuration, exécution et dépannage de la stack Docker du projet Inception.

---

## 1. Vue d'ensemble

La stack s'exécute sur une VM Debian et est orchestrée par Docker Compose. Trois services personnalisés communiquent via un réseau bridge privé (`inception_network`) :

- `nginx` : point d'entrée unique, écoute uniquement sur le port `443` (TLSv1.2/1.3) et reverse-proxy vers PHP-FPM.
- `wordpress` (PHP-FPM) : exécution PHP via PHP-FPM sur le port interne `9000`.
- `mariadb` : base de données MySQL/MariaDB sur le port interne `3306`.

## 2. Prérequis & configuration de l'hôte

- VM Debian (VirtualBox ou équivalent)
- Logiciels requis sur l'hôte : Docker Engine, Docker Compose (plugin), Make

Installer rapidement sur Debian :

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg lsb-release
# Installer Docker (suivre la doc officielle) puis :
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin make
```

- Ajouter la redirection locale dans `/etc/hosts` :

```text
127.0.0.1 avauclai.42.fr
```

## 3. Structure du dépôt

- `Makefile` — automatise la création des dossiers, l'initialisation des secrets, la construction des images et le démarrage des conteneurs
- `srcs/` — fichiers de configuration et Dockerfiles
- `secrets/` — fichiers secrets locaux (exclu via `.gitignore`)

Exemple d'arborescence :

```
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── .gitignore
├── secrets/            # créé par make, ignoré par git
│   ├── credentials.txt
│   ├── db_password.txt
│   ├── db_root_password.txt
│   └── wp_user_password.txt
└── srcs/
    ├── .env
    ├── .env.example
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/   (Dockerfile, conf/, tools/)
        ├── nginx/     (Dockerfile, conf/, tools/)
        └── wordpress/ (Dockerfile, conf/, tools/)
```

## 4. Construction et gestion de la stack

Toutes les opérations se font depuis la racine du dépôt avec le `Makefile` :

```bash
make        # build + up (dossiers hôtes, demande les secrets manquants, images personnalisées, conteneurs en detach)
make stop   # stop (conserve volumes et images)
make start  # start des conteneurs existants
make status # état des conteneurs
make down   # stop + suppression des conteneurs et du réseau
make fclean # Réinitialisation complète (supprime images, volumes hôtes et données) — ATTENTION
```

Notes : les images sont construites à partir de `debian:bookworm` et ne doivent pas utiliser le tag `latest`.

## 5. Configuration (env, secrets, volumes)

- `srcs/.env` : paramètres non sensibles (domaines, noms de BD, utilisateurs non sensibles).
- `secrets/` : mots de passe sensibles (db root, db user, wp admin) fournis sous forme de fichiers et injectés via `/run/secrets/`.
- Fichiers requis dans `secrets/` (demandés par `make` s'ils manquent) : `credentials.txt` (mdp admin WP), `wp_user_password.txt` (mdp du 2ᵉ utilisateur WP), `db_password.txt`, `db_root_password.txt`
- Volumes : utilisation de volumes Docker nommés avec l'option `local` pointant vers des répertoires hôtes (ex. `/home/avauclai/data/wordpress`, `/home/avauclai/data/mariadb`) pour persistance.

Commandes Docker Compose équivalentes (depuis la racine) :

```bash
docker compose -f srcs/docker-compose.yml up -d --build
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml down
```

## 6. Données et persistance

- Base de données : volume nommé `srcs_mariadb_data`, données dans `/home/avauclai/data/mariadb` (monté sur `/var/lib/mysql`).
- Fichiers WordPress : volume nommé `srcs_wordpress_data`, données dans `/home/avauclai/data/wordpress` (monté sur `/var/www/wordpress` dans `wordpress` et `nginx`).
- Les données survivent à `make down` et au redémarrage de la VM. Seul `make fclean` les supprime.

```bash
docker volume ls
docker volume inspect srcs_mariadb_data      # "device": "/home/avauclai/data/mariadb"
docker network ls
docker network inspect srcs_inception_network
```

## 7. Débogage et inspection

- Voir les logs :

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

- Accéder à un shell dans un conteneur :

```bash
docker exec -it <container_name> bash
```

- Vérifier la négociation TLS :

```bash
curl -v -k https://avauclai.42.fr
```

## 8. Conseils pour les contributeurs

- Respecter les consignes de sécurité (ne pas committer les secrets)
- Tester les modifications d'image localement avant soumission
- Mettre à jour `USER_DOC.md` et `README.md` si l'interface publique ou les commandes changent

---

