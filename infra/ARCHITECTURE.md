# Architecture of docker-gs-pi

Dev: runs on Azure Container Apps (consumption), single Go container on port 8080, no databases/caches/queues, image stored in ACR, logs in Log Analytics, managed identity provided.

## How it runs, end to end

Each stage starts once the one before it is done, and says who takes each step.

1. **The plan**: Infrastructure automation: Reads the repository (divyagodi42/docker-gs-ping: its code, ports, databases and queues); You: Confirm the plan (Its services, sizes and where it runs).
2. **The pull request**: Infrastructure automation: The AI writes the pull request (The Terraform and its pipeline, in divyagodi42/docker-gs-ping, held to the automated checks); You: Set up the sign-in, once (In Microsoft Entra ID: the deployment identity, its federated credential and its roles; the variables the pipeline reads in GitHub Actions).
3. **Its checks**: GitHub Actions: Validate, scan, plan (GitHub Actions plans against dev, signed in to Azure as the deployment identity, with OpenID Connect: no secret); Infrastructure automation: Follows and fixes (The AI fixes what fails, trying each fix on your runners before it pushes it, and asks you only for what a person must give).
4. **The merge**: You: Review and merge (Nothing is applied before the merge).
5. **dev**: GitHub Actions: Deploy dev (Right after the merge); Azure: dev in Azure (Container Apps environment, Container App, Container Registry, Managed identity and 1 more).
6. **The application**: Application automation: The AI designs its deployment (Starts once the infrastructure is deployed: build, checks, image); Application automation: Sets its settings (From the infrastructure just deployed, before it deploys; it says what only you can set); GitHub Actions: Deploys it (To dev, in the same order); Application automation: Follows each version (Fixes a failed deployment; when something is wrong, you choose: roll back first or investigate).

## What the Terraform builds

```mermaid
flowchart LR
  subgraph users["Outside"]
    n_users(["Users<br/>Over HTTPS"])
    n_pipeline(["CI/CD pipelines<br/>Build, push images, deploy"])
  end
  subgraph compute["Container Apps environment"]
    n_container_app["Container App<br/>0.25 vCPU · 0.5 GiB"]
  end
  subgraph platform["Platform"]
    n_container_registry["Container Registry<br/>Basic"]
    n_managed_identity["Managed identity<br/>User-assigned"]
    n_log_analytics["Log Analytics and Application Insights<br/>Pay as you go, by the GB"]
    n_key_vault["Key Vault"]
  end
  n_users -->|HTTPS| n_container_app
  n_container_registry -->|images| n_container_app
  n_container_app -->|signs in as| n_managed_identity
  n_container_app -->|logs and traces| n_log_analytics
  n_container_app -->|reads secrets| n_key_vault
  n_pipeline -->|deploys| n_container_app
  n_pipeline -->|pushes images| n_container_registry
```

## Standards

How this design meets the well-architected pillars and your organisation’s architecture standards, from the confirmed plan and the Terraform beside this file.

### Security

| Standard | Status | How |
| --- | --- | --- |
| No secrets in code or pipelines (required) | Met | Connection strings and passwords the services issue are kept in Key Vault; the app reads them with its identity. Pipelines sign in with OpenID Connect, without stored keys. |
| Passwordless access with an identity (required) | Met | The app signs in to every service as a managed identity: no passwords or keys. |
| Web application firewall in front of the public app | Not applicable | No prod environment in this plan. |
| Data reachable only from the application | Not applicable | The plan keeps no data services. |
| Encrypted in transit (TLS 1.2 or later) (required) | Met | Services that offer it require TLS 1.2 or later; the application is served over HTTPS. |

### Reliability

| Standard | Status | How |
| --- | --- | --- |
| Database backups | Not applicable | The plan has no database. |
| Survives a zone failure in prod | Not applicable | No prod database in this plan. |

### Operational excellence

| Standard | Status | How |
| --- | --- | --- |
| Central logs, metrics and traces (required) | Met | Log Analytics and Application Insights collect the application’s logs and metrics. |
| Every resource tagged (required) | Met | Every resource carries application, environment and managed-by. |
| Consistent names (required) | Met | Names follow your pattern {type}-{app}-{env}-{region}-{nn}, within each resource type’s rules. |
| Changed only through its pipeline (required) | Met | The infrastructure has its own pipeline: validate, security scan (Checkov) and plan on pull requests, then apply each environment after the merge. |
| Allowed regions only | Met | southindia is allowed: your standards list no regions. |

### Cost optimization

| Standard | Status | How |
| --- | --- | --- |
| Smaller outside prod | Met | Outside prod the app scales to zero replicas when idle; prod keeps one. |
| Budget alerts per environment | Met | Each environment has a monthly budget (50 for dev: its estimate and a quarter more, in the billing currency). The subscription’s owners hear when the month is forecast to pass 80% of it, and when it is spent. |

### Performance efficiency

| Standard | Status | How |
| --- | --- | --- |
| Scales with traffic (required) | Met | Container Apps adds replicas with traffic: 1 to 5 in prod. |
