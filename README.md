# data-mcmh-gcp-workflows

> **MCMH — Multi-Channel Marketing Hub**
> Google Cloud Workflows for orchestrating ETL pipelines across the Ashley Furniture marketing data ecosystem.

---

## Overview

This repository contains [Google Cloud Workflows](https://cloud.google.com/workflows) definitions for the **Multi-Channel Marketing Hub (MCMH)** platform at **Ashley Furniture**.

MCMH is a centralised data hub built on **BigQuery** that aggregates marketing-relevant data from across the organisation. It serves two primary directions of data movement:

| Direction | Description |
|-----------|-------------|
| **Inbound** | ETL pipelines that extract data from various source systems and load it into the BigQuery hub |
| **Outbound** | ETL pipelines that distribute data from the BigQuery hub to marketing channels and downstream systems |

The workflows in this repository are **orchestration-focused** — they coordinate calls to other services rather than performing computation themselves.

---

## What the Workflows Do

The workflows primarily orchestrate:

- **BigQuery APIs** — Execute stored procedures, run SQL jobs, manage datasets and tables
- **Google Cloud Storage (GCS)** — File management operations (e.g. deleting staged files after ingestion)
- **Cloud Functions** — Trigger serverless functions for lightweight transformation or integration tasks
- **Kubernetes-hosted APIs** — Call internal APIs running on GKE for more complex processing

---

## Data Flow

### Inbound — Sources → BigQuery Hub

Source systems (CRMs, ad platforms, transactional databases, flat files, etc.) are extracted and loaded into the central BigQuery hub via orchestrated ETL workflows.

```
[Source Systems]  →  [Cloud Workflows]  →  [BigQuery Hub]
  CRMs                  (orchestrate)         MCMH Dataset
  Ad Platforms          BQ Stored Procs
  Internal DBs          Cloud Functions
  Flat Files / GCS      GKE APIs
```

### Outbound — BigQuery Hub → Marketing Channels & Downstream

Curated data from the hub is pushed out to marketing platforms, activation tools, and downstream business systems.

```
[BigQuery Hub]  →  [Cloud Workflows]  →  [Destinations]
  MCMH Dataset       (orchestrate)         Marketing Channels
                      BQ Stored Procs       Downstream Systems
                      Cloud Functions       Ad Platforms
                      GKE APIs              CRM / Activation Tools
```

---

## Repository Structure — Option B: Per-Environment Terraform Roots

This branch implements **Option B** — each environment (`dev`, `stage`, `prod`) has its own Terraform root directory with isolated state, sharing a common reusable module. This provides maximum state isolation and explicit per-environment configuration.

```
data-mcmh-gcp-workflows/
├── workflows/                              # Workflow YAML definitions (shared across envs)
│   ├── inbound-ad-platform-load/
│   │   └── workflow.yaml                   # Inbound ETL: ad platform → BigQuery
│   └── outbound-audience-export/
│       └── workflow.yaml                   # Outbound: BigQuery → marketing channels
│
├── modules/                                # Shared Terraform modules
│   └── workflow/                           # Reusable module: workflow + scheduler pair
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── infra/                                  # Per-environment Terraform roots
│   ├── dev/
│   │   ├── main.tf                         # Module calls for each workflow
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── providers.tf
│   │   ├── backend.tf                      # GCS state: prefix=workflows-dev
│   │   └── terraform.tfvars                # Dev-specific values
│   ├── stage/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── providers.tf
│   │   ├── backend.tf                      # GCS state: prefix=workflows-stage
│   │   └── terraform.tfvars                # Stage-specific values
│   └── prod/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── backend.tf                      # GCS state: prefix=workflows-prod
│       └── terraform.tfvars                # Prod-specific values
│
├── cloudbuild/                             # Cloud Build CI/CD pipelines
│   ├── cloudbuild-pr.yaml                  # PR trigger → validate + terraform plan
│   └── cloudbuild-apply.yaml               # Deploy trigger → terraform apply
│
├── scripts/                                # Helper scripts
│   └── validate-workflows.py              # YAML syntax + structure validation
│
├── .gitignore
└── README.md
```

### How It Works

1. **Developers** create or edit workflow YAML files under `workflows/<workflow-name>/`.
2. **Shared module** (`modules/workflow/`) defines the `google_workflows_workflow` + `google_cloud_scheduler_job` resource pair once.
3. **Each environment root** (`infra/dev/`, `infra/stage/`, `infra/prod/`) calls the shared module for each workflow, with environment-specific values in `terraform.tfvars`.
4. **Adding a new workflow** requires: (a) adding the YAML folder, and (b) adding a module call in each environment's `main.tf`.
5. **State isolation** — each environment has its own `backend.tf` with a unique GCS prefix, so `terraform apply` in dev cannot affect prod state.

### Scheduling

Each workflow has a Cloud Scheduler job created via the shared module. Schedules are **paused in dev and stage**, **active in prod only** — controlled via `schedules_paused` in each environment's `terraform.tfvars`.

### Trade-offs

| ✅ Pros | ⚠️ Cons |
|--------|---------|
| Full state isolation per environment | More files to maintain (3 root directories) |
| Can deploy one env without touching others | Adding a workflow requires editing 3 `main.tf` files |
| Easy to diff env configs side by side | Some code duplication across env roots |
| Familiar pattern for Terraform teams | Requires discipline to keep envs in sync |

---

## CI/CD

Workflows are deployed automatically via **Cloud Build** and **Terraform** across three environments:

| Environment | Trigger | Approval |
|-------------|---------|----------|
| **dev** | Automatic on merge to `main` | None |
| **stage** | Manual Cloud Build trigger | Required |
| **prod** | Manual Cloud Build trigger | Required |

---

## Technology Stack

| Component | Technology |
|-----------|------------|
| Workflow orchestration | [Google Cloud Workflows](https://cloud.google.com/workflows) |
| Infrastructure as Code | [Terraform](https://www.terraform.io/) |
| CI/CD | [Google Cloud Build](https://cloud.google.com/build) |
| Data hub | [Google BigQuery](https://cloud.google.com/bigquery) |
| File storage | [Google Cloud Storage](https://cloud.google.com/storage) |
| Serverless compute | [Google Cloud Functions](https://cloud.google.com/functions) |
| Container APIs | [Google Kubernetes Engine (GKE)](https://cloud.google.com/kubernetes-engine) |

---

## Getting Started

> Prerequisites and local development instructions will be added once the repository structure is finalised.

---

## Related Repositories

| Repository | Description |
|------------|-------------|
| *(TBD)* | MCMH BigQuery stored procedures and data models |
| *(TBD)* | MCMH Cloud Functions |
| *(TBD)* | MCMH infrastructure (projects, networking, IAM) |

