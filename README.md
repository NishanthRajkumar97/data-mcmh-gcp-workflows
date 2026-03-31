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

## Repository Structure

> **Note:** The repository structure is currently being finalised. See [`temp/repo-structure-options.html`](temp/repo-structure-options.html) for the options under consideration.

Once settled, the structure will follow one of these patterns:

```
data-mcmh-gcp-workflows/
├── workflows/          # Workflow YAML definitions
├── terraform/          # Infrastructure-as-Code for deploying workflows
├── cloudbuild/         # CI/CD pipeline configurations (Cloud Build)
├── modules/            # Reusable Terraform modules
├── scripts/            # Helper scripts (validation, linting)
└── temp/               # (git-ignored) Analysis & brainstorming docs
```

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

