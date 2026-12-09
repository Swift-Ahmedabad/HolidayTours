# Build the image and start the container in detached mode
docker compose up --build -d

# Follow application logs
docker compose logs -f app

# Or build and run directly with Docker CLI:
# docker build -t holiday-tours .
# docker run -d --name holiday-tours \
#   -p 8080:8080 \
#   -v holiday-tours-data:/data \
#   holiday-tours
