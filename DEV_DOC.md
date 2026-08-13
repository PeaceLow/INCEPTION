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
├── secrets/
└── srcs/
  ├── .env
  └── docker-compose.yml
```

## 4. Construction et gestion de la stack

Toutes les opérations se font depuis la racine du dépôt avec le `Makefile` :

```bash
make        # build + up (dossiers hôtes, images personnalisées, conteneurs en detach)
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
- Fichier dans secrets requis : creditentials.txt (mdp admin WP), db_password.txt, db_root_password.txt, wp_user_password.txt (WP user password)
- Volumes : utilisation de volumes Docker nommés avec l'option `local` pointant vers des répertoires hôtes (ex. `/home/avauclai/data/wordpress`, `/home/avauclai/data/mariadb`) pour persistance.

## 6. Débogage et inspection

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

## 7. Conseils pour les contributeurs

- Respecter les consignes de sécurité (ne pas committer les secrets)
- Tester les modifications d'image localement avant soumission
- Mettre à jour `USER_DOC.md` et `README.md` si l'interface publique ou les commandes changent

---

