terraform {
  backend "gcs" {
    bucket = "ashley-mcmh-terraform-state"
    # prefix is set via -backend-config in Cloud Build per environment:
    #   -backend-config="prefix=workflows-dev"
    #   -backend-config="prefix=workflows-stage"
    #   -backend-config="prefix=workflows-prod"
  }
}

