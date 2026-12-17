This project has been created as part of the 42 curriculum by *avauclai*.

# DOCUMENTATION UTILISATEUR — Inception

Guide concis destiné aux administrateurs et utilisateurs pour gérer, accéder et vérifier l'infrastructure Docker multi-conteneurs du projet **Inception**.

---

## Prérequis & configuration de l'hôte

- VM dédiée sous Debian (hôte)
- Logiciels requis : Docker Engine, Docker Compose (plugin), Make
- Ajoutez la redirection locale dans `/etc/hosts` :

```text
127.0.0.1 avauclai.42.fr
```

## Commandes principales (Makefile)

Toutes les opérations (build, démarrage, arrêt, nettoyage) s'effectuent via le `Makefile` à la racine du dépôt.

```bash
make        # construit et démarre la stack (dossiers hôtes, secrets, images, conteneurs)
make stop   # arrête les services (sans supprimer les volumes)
make start  # démarre les services arrêtés
make status # affiche l'état des conteneurs
make down   # arrête et supprime les conteneurs + réseau interne
make fclean # réinitialisation complète : supprime images, volumes hôtes et données (USE WITH CAUTION)
```

## Accès aux services

- NGINX est le point d'entrée unique et n'expose que le port 443 (TLSv1.2/1.3). Le port 80 est désactivé.

Accéder au site WordPress :

```text
https://avauclai.42.fr
```

L'authentification au tableau de bord :

```text
https://avauclai.42.fr/wp-login.php
```

Remarque SSL : le certificat est auto-signé localement ; le navigateur affichera un avertissement de sécurité attendu. Autorisez l'exception pour continuer.

## Identifiants et sécurité

- Ne stockez jamais de mots de passe sensibles dans les Dockerfiles ou le dépôt.
- Les variables non sensibles sont dans `srcs/.env` (nom de domaine, noms de BD, etc.).
- Les identifiants sensibles sont fournis via Docker Secrets (dossier `secrets/`) et sont exclus du dépôt par `.gitignore`.

Où trouver chaque identifiant :

| Compte | Nom d'utilisateur | Mot de passe |
|---|---|---|
| Admin WordPress | `WP_ADMIN_USER` dans `srcs/.env` | `secrets/credentials.txt` |
| Utilisateur WordPress (auteur) | `WP_USER` dans `srcs/.env` | `secrets/wp_user_password.txt` |
| Utilisateur MariaDB | `MYSQL_USER` dans `srcs/.env` | `secrets/db_password.txt` |
| root MariaDB | `root` | `secrets/db_root_password.txt` |

Au premier `make`, les mots de passe manquants sont demandés au clavier. Pour en changer : supprimer les fichiers de `secrets/`, puis `make re` (attention, cela efface les données).

## Vérifications et dépannage rapide

1) Vérifier que les conteneurs tournent :

```bash
docker ps
```

2) Vérifier la négociation TLS :

```bash
curl -v -k https://avauclai.42.fr
```

3) Se connecter à la base de données :

```bash
docker exec -it mariadb mysql -u root -p     # mot de passe : secrets/db_root_password.txt
SHOW DATABASES; USE wordpress_db; SHOW TABLES;
```

4) Vérifier la persistance des données :
- Créez/modifiez un article sur WordPress.
- Exécutez `make down` puis `make`.
- Les modifications doivent persister (données stockées sous `/home/avauclai/data/`).

## Bonnes pratiques

- Utiliser Docker Secrets pour les mots de passe.
- Ne pas exposer d'autres ports que nécessaire depuis l'hôte.
- Sauvegarder le dossier `/home/avauclai/data/` avant d'exécuter `make fclean`.

---


