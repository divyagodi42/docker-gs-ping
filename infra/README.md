# Infrastructure for docker-gs-pi

Written from the confirmed hosting plan:

Dev: runs on Azure Container Apps (consumption), single Go container on port 8080, no databases/caches/queues, image stored in ACR, logs in Log Analytics, managed identity provided.

## Layout

```text
infra/
  main.tf
  variables.tf
  outputs.tf
  versions.tf
  env/
    dev.tfvars
  modules/
    application-insights/
    budget/
    container-app/
    container-apps-environment/
    container-registry/
    key-vault/
    log-analytics/
    managed-identity/
    role-assignment/
```

- `main.tf` uses the modules. `variables.tf` lists what each environment sets, and `outputs.tf` what the pipelines read.
- `env/<environment>.tfvars` holds one environment’s values, and nothing else. The code is the same everywhere: only the values differ.
- `modules/<resource>/` is one reusable module per resource, with its own variables and outputs. Copy one to another project, or change it here, and every environment picks it up through the pipeline.

Each environment has its own state and its own identity. To add an environment, add its file in `env/` with its own values: it uses the same modules, with its own settings, state, identity and approval.

Non-production and production never share a folder. Production’s Terraform is in its own folder, with its own copy of the modules, settings, state, identity and approval, and it runs only when someone starts it by hand.

## Run

State lives in an Azure storage account, one file per environment. The pipeline signs in with OpenID Connect (no secrets). The pipeline runs, for dev:

```sh
terraform init \
  -backend-config="resource_group_name=<state resource group>" \
  -backend-config="storage_account_name=<state storage account>" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=docker-gs-pi-dev.tfstate"
terraform plan -var-file=env/dev.tfvars -out=tfplan
terraform apply tfplan
```

Before that, on every pull request: `terraform fmt -check -recursive`, `tflint --recursive`, `terraform validate`, and a Checkov scan.

## Budget

Each environment has a monthly budget (`monthly_budget`, in the subscription's billing currency: the estimate is in US dollars, so set your own amount if you pay in another currency). The subscription's owners, and the addresses in `budget_alert_emails`, hear when the month is forecast to pass 80% of it and when it is spent. Set it to 0 where the subscription's offer has no budgets.

## Secrets

Nothing secret is in these files. The application signs in to Azure services with its managed identity. Where a service still issues a secret (a connection string or a password), Terraform writes it straight into Key Vault and the application reads it through a Key Vault reference.
