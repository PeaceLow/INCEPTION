NAME = inception

SRCS_DIR = srcs
COMPOSE_FILE = $(SRCS_DIR)/docker-compose.yml

all: up

up: create_dirs
	docker compose -f $(COMPOSE_FILE) up -d --build

down:
	docker compose -f $(COMPOSE_FILE) down

stop:
	docker compose -f $(COMPOSE_FILE) stop

start:
	docker compose -f $(COMPOSE_FILE) start

status:
	docker compose -f $(COMPOSE_FILE) ps

create_dirs:
	@sudo mkdir -p /home/avauclai/data/wordpress
	@sudo mkdir -p /home/avauclai/data/mariadb
	@mkdir -p secrets
	@if [ ! -f secrets/db_root_password.txt ] || [ ! -f secrets/db_password.txt ] || [ ! -f secrets/wp_user_password.txt ] || [ ! -f secrets/credentials.txt ]; then \
		touch secrets/credentials.txt; \
		touch secrets/db_password.txt; \
		touch secrets/db_root_password.txt; \
		touch secrets/wp_user_password.txt; \
		echo "ERREUR : Les fichiers de secrets étaient manquants."; \
		echo "Des fichiers vides ont été créés automatiquement dans le dossier 'secrets/'."; \
		echo "Veuillez les remplir avec vos mots de passe avant de relancer 'make'."; \
		exit 1; \
	fi

clean: down
	@docker system prune -a --force

fclean: clean
	@sudo rm -rf /home/avauclai/data/wordpress/*
	@sudo rm -rf /home/avauclai/data/mariadb/*
	@docker volume rm $$(docker volume ls -q) 2>/dev/null || true

re: fclean all

.PHONY: all up down stop start status create_dirs clean fclean re
