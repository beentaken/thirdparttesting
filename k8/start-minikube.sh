#!/usr/bin/env bash
set -e

echo "Checking Docker..."
if ! docker version >/dev/null 2>&1; then
    echo "Docker is not running or you lack permission. Start Docker first."
    exit 1
fi

echo "Starting Minikube with Docker driver..."
minikube start --driver=docker --cpus=2 --memory=4096

echo
minikube status
echo
minikube kubectl -- get nodes