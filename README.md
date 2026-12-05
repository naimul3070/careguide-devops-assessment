# Care Guide – DevOps Assessment

Containerized FastAPI application with CI/CD, Kubernetes, Terraform, Ansible, monitoring, centralized logging, and system health checks.

## Technology Stack

- Python, FastAPI, Uvicorn
- Docker and Docker Compose
- GitHub Actions and GHCR
- Terraform and Ansible
- Kubernetes (Kind), Helm, kubectl
- Prometheus, Grafana, Node Exporter, cAdvisor
- Loki and Grafana Alloy
- Trivy container image scanning

## Infrastructure Architecture

The assessment uses three Ubuntu virtual machines on a private network.

| VM | Private IP | Role |
|---|---|---|
| NaimulLinux01 | 192.168.12.29 | DevOps control machine, Git, Terraform, Ansible, Kind |
| NaimulLinux02 | 192.168.12.30 | FastAPI application, Docker, Node Exporter, cAdvisor, Alloy |
| NaimulLinux03 | 192.168.12.31 | Prometheus, Grafana, Loki |

### Monitoring Flow

- Prometheus collects application and infrastructure metrics.
- Grafana provides application, infrastructure, and container dashboards.
- Grafana Alloy collects Docker container logs.
- Loki stores and serves centralized logs.

## Repository Structure

```text
.github/workflows/   GitHub Actions CI/CD
app/                 FastAPI application
tests/               Automated tests
ansible/             VM configuration playbooks
k8s/base/            Kubernetes manifests
monitoring/          Prometheus, Grafana, Loki, Alloy
scripts/             System health check
terraform/           AWS infrastructure modules
Dockerfile           Multi-stage container build
docker-compose.yml   Local application deployment
```

## Application

The FastAPI service exposes three endpoints:

| Endpoint | Purpose |
|---|---|
| `/` | Application information |
| `/health` | Health check |
| `/metrics` | Prometheus metrics |

### Run Locally

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8080
```

### Run with Docker Compose

```bash
docker compose up -d --build
docker compose ps
```

### Run Tests

```bash
pip install -r requirements-dev.txt
ruff check .
pytest --cov=app --cov-report=term-missing --cov-fail-under=90
```

## CI/CD Pipeline

GitHub Actions automates validation, testing, security scanning, and container publishing.

Pipeline stages:
1. Install dependencies and run Ruff linting.
2. Run automated tests with a minimum 90% coverage requirement.
3. Validate the Docker build with Hadolint.
4. Scan the container image with Trivy for critical vulnerabilities.
5. Build and publish multi-platform Docker images to GitHub Container Registry (GHCR).

Published image:
`ghcr.io/naimul3070/careguide-api:latest`

The workflow publishes images on pushes to the main branch and version tags. AWS deployment was not executed because AWS access was unavailable.

## Ansible Configuration

Ansible manages the application and monitoring VMs using SSH and the project inventory.

Inventory: `ansible/inventory.ini`

Verify connectivity:
```bash
ansible careguide_servers -m ping
```

Run the Docker installation playbook:
```bash
ansible-playbook ansible/playbooks/docker.yml
```

## Kubernetes Deployment

The application runs on a local Kind cluster with two replicas.

Kubernetes features:
- Namespace, ConfigMap, Deployment, and NodePort Service.
- Startup, readiness, and liveness probes.
- CPU and memory requests and limits.
- Non-root container, read-only root filesystem, and dropped capabilities.
- Horizontal Pod Autoscaler: 2–4 replicas, 70% target CPU utilization.
- Rolling updates and rollback support.

Deploy and verify:
```bash
kubectl apply -f k8s/base/careguide.yaml
kubectl rollout status deployment/careguide-api -n careguide
kubectl get deployments,pods,svc,hpa -n careguide
```

Rollback:
```bash
kubectl rollout undo deployment/careguide-api -n careguide
```

Note: The Metrics Server kubelet TLS workaround is used only in the local Kind lab, not as a production configuration.

## Monitoring and Observability

Monitoring runs on NaimulLinux03.

- Prometheus: metrics collection and alert rule evaluation.
- Grafana: application, infrastructure, and container dashboards.
- Loki: centralized Docker log storage.
- Grafana Alloy: Docker log collection and forwarding.
- Node Exporter: host-level metrics.
- cAdvisor: container-level metrics.

Prometheus scrape targets:
- CareGuide API: 192.168.12.30:8080
- Node Exporter: 192.168.12.30:9100
- cAdvisor: 192.168.12.30:8081
- Prometheus: localhost:9090

Configured alert rules:
- CareGuideApplicationDown
- CareGuideHighErrorRate
- CareGuideDiskUsageHigh
- CareGuideContainerMemoryHigh

Grafana dashboards:
- Care Guide - Application Performance
- Care Guide - Infrastructure
- Care Guide - Container Monitoring

## System Health Check

The `scripts/system_health.sh` script checks:
- CPU load, memory, and disk usage.
- Docker daemon availability.
- Kubernetes node, deployment, and HPA status.
- CareGuide API health endpoint.

Run the health check:
```bash
chmod +x scripts/system_health.sh
./scripts/system_health.sh
```

The completed lab verification reported HEALTHY with 8 PASS, 0 WARN, and 0 FAIL.

## Terraform – AWS Infrastructure

Terraform source modules are provided for AWS infrastructure provisioning:
- Network: VPC, public subnets, Internet Gateway, and routing.
- Security: security groups with restricted SSH access.
- Compute: EC2 instance configuration.
- ECR: container registry.
- Monitoring: CloudWatch logs, alarms, and dashboard.

Validation performed:
```bash
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
```

Both initialization (without backend) and validation completed successfully.

Important: No AWS account access was available for this assessment. Terraform source code is included, but no live AWS resources were provisioned. Configure the backend bucket, key pair, and authorized SSH CIDR before deployment.

## Security Notes

- Application containers run as a non-root user.
- Kubernetes workloads use restricted security contexts.
- SSH access is restricted to authorized CIDR ranges in Terraform.
- Monitoring services use private network bindings in the lab.
- Grafana credentials are stored outside the Git repository.
- Trivy scans container images for critical vulnerabilities.

## Source Code

GitHub Repository: https://github.com/naimul3070/careguide-devops-assessment
