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

## Repository Structure — Option A: Flat Workflows + Shared Terraform

This branch implements **Option A** — a simple, flat structure where each workflow has an explicit Terraform resource block, and a single Terraform root module is shared across all environments using `.tfvars` files.

```
data-mcmh-gcp-workflows/
├── workflows/                              # Workflow YAML definitions
│   ├── inbound-ad-platform-load/
│   │   └── workflow.yaml                   # Inbound ETL: ad platform → BigQuery
│   └── outbound-audience-export/
│       └── workflow.yaml                   # Outbound: BigQuery → marketing channels
│
├── terraform/                              # Single shared Terraform root
│   ├── main.tf                             # Explicit resource per workflow + scheduler
│   ├── variables.tf                        # Input variables
│   ├── outputs.tf                          # Output values
│   ├── providers.tf                        # Provider & version constraints
│   ├── backend.tf                          # GCS remote state (prefix per env)
│   └── environments/                       # Per-environment variable values
│       ├── dev.tfvars
│       ├── stage.tfvars
│       └── prod.tfvars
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
2. **Terraform** has an explicit `google_workflows_workflow` + `google_cloud_scheduler_job` resource block per workflow in `main.tf`.
3. **Adding a new workflow** requires: (a) adding the YAML folder, and (b) adding resource blocks in `main.tf`.
4. **Environment differences** (project ID, service accounts, schedule pause state) are handled by `.tfvars` files — one per environment.

### Scheduling

Each workflow has a corresponding Cloud Scheduler job defined in `terraform/main.tf`. Schedules are **paused in dev and stage**, **active in prod only** — controlled via the `schedules_paused` variable in each `.tfvars` file.

### Trade-offs

| ✅ Pros | ⚠️ Cons |
|--------|---------|
| Simple and easy to understand | Adding a workflow requires editing `main.tf` |
| Single Terraform state per env | All workflows deploy together |
| Low barrier for new team members | Can get unwieldy at 50+ workflows |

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

