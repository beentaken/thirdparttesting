@echo off
echo Checking Docker...
docker version >nul 2>&1
if errorlevel 1 (
    echo Docker is not running. Please start Docker Desktop first.
    pause
    exit /b 1
)

echo Starting Minikube with Docker driver...
minikube start --driver=docker --cpus=2 --memory=4096
if errorlevel 1 (
    echo Minikube failed to start.
    pause
    exit /b 1
)

echo.
minikube status
echo.
minikube kubectl -- get nodes
pause