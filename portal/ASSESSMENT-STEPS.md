# Care Guide — Examiner Assessment Guide

## 1. Access the Examiner Portal
Open: https://assessment.naimul.cloud

Login using the examiner credentials provided separately.

## 2. Application Verification
- Open https://careguide.naimul.cloud/
- Check API health: https://careguide.naimul.cloud/health
- Check application metrics: https://careguide.naimul.cloud/metrics
- Verify that the API responds successfully.

## 3. Monitoring and Observability
- Grafana: https://grafana.naimul.cloud/
- Review application, infrastructure and container dashboards.
- Review Prometheus metrics through the configured Grafana data sources.
- Review centralized application logs through Loki and Grafana.

Prometheus and Loki are internal monitoring services. Do not expose their ports publicly.

## 4. Infrastructure Overview

| Server | Public IP | Role |
|---|---|---|
| VM1 | 118.179.157.123 | Control Server |
| VM2 | 118.179.157.125 | Application Server |
| VM3 | 118.179.157.127 | Monitoring Server |

## 5. SSH Server Access

All three servers use the Ubuntu account. SSH credentials will be provided separately.

Connect from your terminal:

VM1 — Control Server:
`ssh ubuntu@118.179.157.123`

VM2 — Application Server:
`ssh ubuntu@118.179.157.125`

VM3 — Monitoring Server:
`ssh ubuntu@118.179.157.127`

## 6. Source Code
GitHub Repository:
https://github.com/naimul3070/careguide-devops-assessment

Review the application, Docker configuration, GitHub Actions CI/CD, Terraform infrastructure code, Ansible automation and Kubernetes manifests.

## 7. Kubernetes
Review the local Kubernetes deployment, application replicas, NodePort service, HPA and rollout configuration documented in the repository.

## 8. Terraform and Infrastructure Automation
Review the AWS infrastructure Terraform modules and validation documentation. AWS resource deployment was not performed.

## 9. Assessment Completion
Verify application health, monitoring dashboards, infrastructure configuration, deployment automation and source code.

End of assessment guide.
