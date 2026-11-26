. scripts/course-env.sh
host_port="${COURSE_TD01_PORT:-8080}"
docker run --detach --name td01-web --label course.lab=TD01 --label course.environment=course-lab --publish "127.0.0.1:${host_port}:8080" "$NGINX_IMAGE"
