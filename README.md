# Wisecow Kubernetes DevOps Project

A containerized Wisecow application deployed on Kubernetes with automated CI/CD, container security scanning, HTTPS/TLS communication, and Bash-based system and application health monitoring.

## Project Overview

This project implements an end-to-end DevOps deployment of the [Wisecow application](https://github.com/nyrahul/wisecow).

The application is containerized using Docker and deployed to a Kubernetes cluster. GitHub Actions automates the build, security scanning, Docker Hub image publishing, and Kubernetes deployment process.

The project also implements HTTPS communication using NGINX Ingress and TLS, along with two Bash scripts for system and application health monitoring.

## Architecture

```text
                   Developer
                       |
                       v
                GitHub Repository
                       |
                       v
                GitHub Actions
                       |
              Self-hosted EC2 Runner
                       |
                Docker Build
                       |
                 Trivy Scan
                       |
                       v
                  Docker Hub
             sachinteenwal/wisecow-app
                       |
                       v
                Kubernetes Cluster
                  (Kind Cluster)
                       |
                 Wisecow Deployment
                    2 Replicas
                       |
                       v
                 ClusterIP Service
                       |
                       v
                 NGINX Ingress
                       |
                    HTTPS/TLS
                       |
                       v
                 Wisecow Application
                   Port 4499
```

## Technology Stack

| Category | Technologies |
|---|---|
| Application | Wisecow, Bash |
| Containerization | Docker, Dockerfile |
| Orchestration | Kubernetes, Kind |
| Networking | Kubernetes Service, NGINX Ingress |
| Security | TLS/HTTPS, Trivy |
| CI/CD | GitHub Actions |
| Container Registry | Docker Hub |
| Infrastructure | AWS EC2, Ubuntu |
| Monitoring | Bash, curl, Linux utilities |
| Version Control | Git, GitHub |

## Project Structure

```text
wisecow-kubernetes-devops/
│
├── .github/
│   └── workflows/
│       └── wisecow-cicd.yml
│
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
│
├── scripts/
│   ├── system-health.sh
│   └── application-health.sh
│
├── logs/
│   └── Generated monitoring logs
│
├── Dockerfile
├── .dockerignore
├── .gitignore
├── wisecow.sh
└── README.md
```

TLS certificates and private keys are excluded from Git using `.gitignore`. The Kubernetes TLS Secret is maintained in the cluster.

## 1. Docker Containerization

The application is packaged using a custom Dockerfile based on Ubuntu 22.04.

The Docker image installs the required dependencies:

- Bash
- Fortune
- Cowsay
- Netcat
- CA certificates

The application listens on port `4499`.

### Build Docker Image

```bash
docker build -t wisecow-app:v1 .
```

### Run Docker Container

```bash
docker run -d \
  --name wisecow \
  -p 4499:4499 \
  wisecow-app:v1
```

### Test Application

```bash
curl http://localhost:4499
```

## 2. Kubernetes Deployment

The application is deployed using a Kind Kubernetes cluster with three nodes:

- Control Plane
- Worker Node 1
- Worker Node 2

The Kubernetes namespace is `wisecow`.

The Deployment maintains two application replicas for availability.

### Create Namespace

```bash
kubectl apply -f k8s/namespace.yaml
```

### Deploy Application

```bash
kubectl apply -f k8s/
```

### Verify Deployment

```bash
kubectl get nodes
kubectl get pods -n wisecow
kubectl get deployment -n wisecow
kubectl get services -n wisecow
kubectl get ingress -n wisecow
```

### Kubernetes Resources

| Resource | Configuration |
|---|---|
| Namespace | wisecow |
| Deployment | wisecow |
| Replicas | 2 |
| Container Port | 4499 |
| Service | wisecow-service |
| Service Type | ClusterIP |
| Ingress | wisecow-ingress |

## 3. HTTPS and TLS Configuration

NGINX Ingress Controller is used to expose the application through HTTP and HTTPS.

A self-signed TLS certificate is configured using a Kubernetes Secret named `wisecow-tls`.

The Ingress hostname is:

```text
wisecow.local
```

HTTPS redirection is enabled using the NGINX annotation:

```yaml
nginx.ingress.kubernetes.io/ssl-redirect: "true"
```

### Verify TLS Secret

```bash
kubectl get secret wisecow-tls -n wisecow
```

### Verify HTTPS

Run this command on the EC2 host:

```bash
curl -k -I \
  --resolve wisecow.local:443:127.0.0.1 \
  https://wisecow.local/
```

Expected response:

```text
HTTP/2 200
```

### Verify HTTP Redirect

```bash
curl -I \
  --resolve wisecow.local:80:127.0.0.1 \
  http://wisecow.local/
```

Expected response:

```text
HTTP/1.1 308 Permanent Redirect
```

**Note:** The project uses a self-signed certificate for demonstration. Browsers may display a certificate warning. A production deployment should use a trusted certificate authority.

## 4. GitHub Actions CI/CD Pipeline

The project uses GitHub Actions to automate the container build and Kubernetes deployment.

Workflow file:

```text
.github/workflows/wisecow-cicd.yml
```

The workflow runs when changes are pushed to the `main` branch or when manually triggered.

### Pipeline Stages

1. Checkout repository.
2. Verify Docker, kubectl and Kubernetes deployment environment.
3. Build Docker image.
4. Scan the image using Trivy.
5. Authenticate with Docker Hub.
6. Tag and push the Docker image.
7. Update the Kubernetes Deployment.
8. Verify Kubernetes rollout.
9. Test the HTTPS endpoint.

### Container Registry

Docker Hub repository:

https://hub.docker.com/r/sachinteenwal/wisecow-app

Images are tagged using the Git commit SHA and `latest`.

### GitHub Repository Secrets

Configure the following secrets under:

`Settings → Secrets and variables → Actions`

| Secret | Purpose |
|---|---|
| DOCKERHUB_USERNAME | Docker Hub username |
| DOCKERHUB_TOKEN | Docker Hub access token |

Never commit access tokens or private credentials to the repository.

### Security Scanning

Trivy is integrated into the pipeline to scan the built Docker image for CRITICAL vulnerabilities.

The pipeline is configured to fail when matching vulnerabilities are found, excluding unfixed vulnerabilities.

## 5. Bash Script – System Health Monitoring

File:

```text
scripts/system-health.sh
```

This script monitors the EC2 system's health.

### Features

- CPU usage monitoring
- Memory usage monitoring
- Disk usage monitoring
- System uptime
- Top five CPU-consuming processes
- Timestamped log generation

### Execute Script

```bash
chmod +x scripts/system-health.sh

./scripts/system-health.sh
```

### View Logs

```bash
cat logs/system-health.log
```

The monitoring report is saved in:

```text
logs/system-health.log
```

## 6. Bash Script – Application Health Checker

File:

```text
scripts/application-health.sh
```

This script checks the availability of the Wisecow application over HTTPS.

### Features

- HTTPS endpoint monitoring
- HTTP response status verification
- Response-time measurement
- Application health status
- Failure detection
- Timestamped logging
- Non-zero exit status when the application is unhealthy

### Execute Script

```bash
chmod +x scripts/application-health.sh

./scripts/application-health.sh
```

### View Logs

```bash
cat logs/application-health.log
```

The script reports:

```text
Application URL: https://wisecow.local/
HTTP Status Code: 200
Application Status: HEALTHY
```

If the endpoint is unavailable, the script reports `UNHEALTHY` and exits with status code `1`.

## 7. Verification Results

The following results were observed during project testing.

| Component | Verification Result |
|---|---|
| Kind Kubernetes Nodes | 3 Nodes Ready |
| Wisecow Deployment | 2/2 Available |
| Application Pods | Running |
| Kubernetes Service | Configured |
| NGINX Ingress | Configured |
| HTTPS Endpoint | HTTP 200 |
| HTTP Redirect | HTTP 308 |
| GitHub Actions | Successful |
| Docker Hub Image Push | Successful |
| Trivy Scan | Integrated |
| System Health Script | Executed Successfully |
| Application Health Script | Executed Successfully |
| Failure Detection | Exit Code 1 |

## 8. Troubleshooting Commands

### Check Kubernetes Pods

```bash
kubectl get pods -n wisecow -o wide
```

### Describe Deployment

```bash
kubectl describe deployment wisecow -n wisecow
```

### Check Ingress Controller

```bash
kubectl get pods -n ingress-nginx
```

### Check Application Logs

```bash
kubectl logs deployment/wisecow -n wisecow
```

### Check Kubernetes Events

```bash
kubectl get events -n wisecow --sort-by=.metadata.creationTimestamp
```

### Check Docker Containers

```bash
docker ps
```

## 9. Learning Outcomes

Through this project, the following DevOps skills were implemented:

- Docker image creation and containerization.
- Kubernetes cluster setup using Kind.
- Kubernetes Deployments, Services and Ingress.
- Application availability through multiple replicas.
- HTTPS and TLS configuration.
- GitHub Actions CI/CD automation.
- Container vulnerability scanning with Trivy.
- Docker Hub image publishing.
- Bash scripting for system monitoring.
- Application health checks and failure detection.
- Git-based version control and deployment automation.

## 10. Author

**Sachin**

GitHub: https://github.com/Sachintee

Docker Hub: https://hub.docker.com/u/sachinteenwal

---

**Project:** Wisecow Kubernetes DevOps Deployment

**Focus Areas:** Docker | Kubernetes | AWS | CI/CD | DevSecOps | Bash Scripting
