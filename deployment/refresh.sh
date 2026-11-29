#!/bin/bash
# Refresh the running container with the latest image

docker rm -f myapp 2>/dev/null || true
docker pull cheesecakeischeesy/lb-site:latest
docker run -d --restart unless-stopped --name myapp -p 80:80 cheesecakeischeesy/lb-site:latest
