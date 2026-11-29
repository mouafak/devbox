#!/bin/sh
set -e
# Supprime les fichiers laissés par une exécution précédente (après stop/start ou
# redémarrage du serveur), sinon dockerd croit qu'il tourne déjà et refuse de démarrer
rm -f /var/run/docker.pid /var/run/docker.sock /var/run/docker/containerd/containerd.pid
# Démarre le Docker interne
dockerd > /var/log/dockerd.log 2>&1 &
for i in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done
docker info >/dev/null 2>&1 || echo "ATTENTION : Docker interne non démarré, voir /var/log/dockerd.log" >&2
# Lance code-server en tant qu'utilisateur dev
exec gosu dev code-server --bind-addr 0.0.0.0:8080 --auth password /home/dev