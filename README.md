# Cloud-Native DevOps & GitOps Lab on Microsoft Azure

**Farzaneh Ashourinia — Software Engineer | M.Sc. Web Engineering, TU Chemnitz**

An independent, hands-on engineering project focused on the complete software delivery lifecycle: building and testing a container image, publishing a versioned artifact, automating deployment, reconciling Kubernetes configuration, and observing the running application.

**[Explore the project case study and real dashboard screenshots](https://farzaneh-ashourinia.dev/projects/devops/)**

## Architecture

Two delivery paths use the same tested, commit-SHA-tagged container image on a single Azure Linux VM.

```mermaid
flowchart TD
    A["Application source<br/>Dockerfile + Nginx"] --> B["GitHub Actions<br/>Build and HTTP smoke test"]
    B --> C["GHCR<br/>Commit-SHA image"]
    B --> D["Deploy job<br/>Azure OIDC + Run Command"]
    B --> E["Update GitOps job"]
    E --> F["Public GitOps repository<br/>Desired image tag"]
    subgraph AZ["Microsoft Azure — Ubuntu VM"]
        H["Docker / Nginx<br/>Direct deployment"]
        G["Argo CD<br/>Automatic reconciliation"] --> I["K3s / Kubernetes<br/>Deployment + ClusterIP Service"]
        I --> J["Application Pods"]
        J --> K["Prometheus"]
        K --> L["Grafana"]
        K --> M["Alertmanager"]
    end
    D --> H
    F --> G
    C --> H
    C --> I
```

Terraform documents the imported Azure resource group and the read-only infrastructure inventory; Helm provides the Kubernetes monitoring stack.

## Engineering implementation

| Area | Tools | Implemented capability |
| --- | --- | --- |
| Cloud infrastructure | Microsoft Azure, Ubuntu | Azure VM hosting Docker and a single-node K3s cluster |
| Continuous integration | GitHub Actions, Docker, GHCR | Build, HTTP smoke test, publish a versioned image |
| Automated deployment | Azure OIDC, Run Command | Pull the tested image, deploy, check HTTP availability; rollback mechanism on failure |
| Kubernetes | K3s, kubectl | Declarative Deployment and Service, resource requests/limits, health probes, replica scaling |
| GitOps | Argo CD | Git-managed image updates, automatic reconciliation and self-healing |
| Observability | Helm, Prometheus, Grafana | Custom dashboard, CPU and memory metrics, replica availability, container restarts |
| Alerting | PrometheusRule, Alertmanager | Availability and restart rules; controlled test alert |
| Infrastructure as Code | Terraform | Import the existing resource group and inspect Azure resources without creating duplicates |

## Repository structure

This public repository stores declarative configuration. Application source, the Dockerfile and the GitHub Actions workflow are maintained separately in the private `azure-devops-lab` repository.

| Configuration | Purpose |
| --- | --- |
| [k8s/website.yaml](k8s/website.yaml) | Application Deployment and Service |
| [infra-config/devops-website.json](infra-config/devops-website.json) | Argo CD Application definition |
| [infra-config/monitoring-values.yaml](infra-config/monitoring-values.yaml) | Helm monitoring configuration |
| [infra-config/farzaneh-dashboard.json](infra-config/farzaneh-dashboard.json) | Grafana dashboard configuration |
| [infra-config/devops-lab-alerts.json](infra-config/devops-lab-alerts.json) | Custom alerting rules |
| [infra-config/terraform/main.tf](infra-config/terraform/main.tf) | Azure Terraform configuration |

## Validated outcomes

These are results from actual lab exercises, not production service-level guarantees.

| Validation | Observed result |
| --- | --- |
| CI/CD workflow #17 | All three jobs succeeded; total duration **1m 24s** |
| Argo CD synchronization | **Healthy / Synced**, automatic sync enabled |
| Grafana availability | **2 of 2 replicas available** in the recorded dashboard |
| Kubernetes self-healing | Scaled the test workload to three replicas and observed automatic replacement of a deleted Pod |
| HTTP availability | Internal Service returned the Nginx lab website |
| Monitoring | Real CPU and memory time series and restart metrics |
| Alert evaluation | A controlled test alert reached the firing state and was removed |
| Terraform | Imported the existing resource group; the initial plan reported no changes |

### Screenshots from the lab

*Captured 2 January 2027. Screenshots are historical evidence, not live status indicators.*

| Evidence | Screenshot |
| --- | --- |
| GitHub Actions — successful pipeline | [View full screenshot](https://farzaneh-ashourinia.dev/projects/devops/evidence/github-actions.webp) |
| Argo CD — workload reconciliation | [View full screenshot](https://farzaneh-ashourinia.dev/projects/devops/evidence/argocd-gitops.webp) |
| Grafana — application monitoring | [View full screenshot](https://farzaneh-ashourinia.dev/projects/devops/evidence/grafana-monitoring.webp) |

[**Open the complete visual case study →**](https://farzaneh-ashourinia.dev/projects/devops/#evidence)

## Operational verification

From an authenticated SSH session on the lab VM, these read-only commands inspect the deployed resources:

```bash
sudo kubectl get nodes
sudo kubectl get deployments,pods,services -n devops-lab
sudo kubectl get applications -n argocd
sudo kubectl get pods -n monitoring
sudo kubectl get prometheusrules -n monitoring
```

The lab VM is powered off between practice sessions to control cloud costs. The documentation and recorded screenshots remain accessible independently of the VM.

## Security and project boundaries

- Azure authentication uses GitHub Actions OIDC federation; deployment credentials and GitOps tokens are not included in this repository.
- Grafana and Argo CD are accessed through SSH tunnels rather than publicly exposed administrative services.
- The lab uses a single-node K3s cluster, not a production high-availability deployment.
- Terraform manages the imported resource group; full VM and network provisioning remains future work.
- Alert notifications to external receivers and long-term metrics retention are not configured.
- The successful CI/CD run included a Node.js 20 deprecation warning for `azure/login@v2`. Updating the action to a compatible newer runtime is a maintenance task.

## Author

**Farzaneh Ashourinia**  
Software Engineer · M.Sc. Web Engineering, Chemnitz University of Technology

[Portfolio](https://farzaneh-ashourinia.dev/) · [LinkedIn](https://www.linkedin.com/in/farzaneh-ashourinia/)
