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
	@for s in db_root_password db_password credentials wp_user_password; do \
		if [ ! -s secrets/$$s.txt ]; then \
			printf "Mot de passe pour $$s : "; \
			stty -echo 2>/dev/null; read pw; stty echo 2>/dev/null; echo; \
			if [ -z "$$pw" ]; then echo "Mot de passe vide, abandon."; exit 1; fi; \
			printf '%s\n' "$$pw" > secrets/$$s.txt; \
			chmod 600 secrets/$$s.txt; \
		fi; \
	done

clean: down
	@docker system prune -a --force

fclean: clean
	@sudo rm -rf /home/avauclai/data/wordpress/*
	@sudo rm -rf /home/avauclai/data/mariadb/*
	@docker volume rm $$(docker volume ls -q) 2>/dev/null || true

re: fclean all

.PHONY: all up down stop start status create_dirs clean fclean re
