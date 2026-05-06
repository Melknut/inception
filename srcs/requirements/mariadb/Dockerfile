FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    mariadb-server \
    && rm -rf /var/lib/apt/lists/*\
    && rm -rf /var/lib/mysql/* 

RUN mkdir -p /run/mysqld && chown -R mysql:mysql /run/mysqld

COPY conf/server.cnf /etc/mysql/mariadb.conf.d/server.cnf

COPY tools/init_db.sh /init_db.sh

RUN chmod +x /init_db.sh

EXPOSE 3306

CMD ["/init_db.sh"]