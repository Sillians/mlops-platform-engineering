up:
	docker compose up -d --build --scale spark-worker=3
	docker login && docker compose up -d --build --scale spark-worker=3
down:
	docker compose down

logs:
	docker compose logs -f spark-master

	docker compose down -v
	docker image rm spark-custom:3.5.7
# 	docker compose build spark-master spark-worker
	docker compose up -d --scale spark-worker=3

