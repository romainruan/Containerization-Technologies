. scripts/course-env.sh
docker run --detach --name td01-web --label course.lab=TD01 --label course.environment=course-lab --publish 127.0.0.1:8080:8080 "$NGINX_IMAGE"
