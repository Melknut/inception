DATA_PATH = /home/arasoloa/data


all:
	mkdir -p $(DATA_PATH)/mariadb
	mkdir -p $(DATA_PATH)/wordpress
	docker compose -f srcs/docker-compose.yml up --build -d

down:
	docker compose -f srcs/docker-compose.yml down

logsmariadb:
	docker compose -f srcs/docker-compose.yml logs mariadb;


logswordpress:	
	docker compose -f srcs/docker-compose.yml logs wordpress;

logsnginx:	
	docker compose -f srcs/docker-compose.yml logs nginx;

clean: down
	docker compose -f srcs/docker-compose.yml down -v --rmi  all

fclean: clean
	sudo rm -rf $(DATA_PATH)
	docker system prune -af

re: fclean all

.PHONY: all down clean fclean re