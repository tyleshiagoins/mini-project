variable "service_name" {
  description = "name of the staging service"
  type        = string
  default     = "task-tracker"
}

variable "service_plan" {
  description = "hosting plan for the service"
  type        = string
  default     = "free"
}

variable "service_region" {
  description = "region where the service runs"
  type        = string
  default     = "oregon"
}

variable "repository_url" {
  description = "github repository containing the application"
  type        = string
  default     = "https://github.com/tyleshiagoins/mini-project"
}

variable "deployment_branch" {
  description = "branch used for staging deployment"
  type        = string
  default     = "main"
}

variable "app_environment" {
  description = "environment for the application"
  type        = string
  default     = "staging"
}

resource "render_web_service" "staging" {
  name              = var.service_name
  plan              = var.service_plan
  region            = var.service_region
  health_check_path = "/health/ready"

  env_vars = {
    APP_ENV = {
      value = var.app_environment
    }
  }

  root_directory = "task-tracker/"

  runtime_source = {
    native_runtime = {
      repo_url      = var.repository_url
      branch        = var.deployment_branch
      runtime       = "python"
      build_command = "bash build_staging.sh"
      auto_deploy   = false
    }
  }

  start_command = "gunicorn app:app --bind 0.0.0.0:$PORT"

  lifecycle {
    ignore_changes = [
      maintenance_mode,
      custom_domains
    ]
  }
}
