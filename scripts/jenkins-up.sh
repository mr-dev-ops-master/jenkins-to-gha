#!/usr/bin/env bash
# Build and run the legacy Jenkins (http://localhost:8080)
set -euo pipefail
cd "$(dirname "$0")/.."
docker build -t jenkins-legacy:1.0 jenkins/
docker rm -f jenkins 2>/dev/null || true
docker run -d --name jenkins -p 8080:8080 -v jenkins_home:/var/jenkins_home jenkins-legacy:1.0
echo "Waiting for Jenkins to start..."
sleep 40
echo "Initial admin password:"
MSYS_NO_PATHCONV=1 docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
echo "Open http://localhost:8080"
