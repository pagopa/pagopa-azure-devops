variable "pagopa-posgw-debtposition-handler" {
  default = {
    repository = {
      organization    = "pagopa"
      name            = "pagopa-posgw-debtposition-handler"
      branch_name     = "refs/heads/main"
      pipelines_path  = ".devops"
      yml_prefix_name = null
    }
    pipeline = {
      enable_code_review = true
      enable_deploy      = true
      sonarcloud = {
        # TODO azure devops terraform provider does not support SonarCloud service endpoint
        service_connection = "SONARCLOUD-SERVICE-CONN"
        org                = "pagopa"
        project_key        = "pagopa_pagopa-posgw-debtposition-handler"
        project_name       = "pagopa-posgw-debtposition-handler"
      }
    }
  }
}

locals {
  # global vars
  pagopa-posgw-debtposition-handler-variables = {
    cache_version_id = "v1"
    default_branch   = var.pagopa-posgw-debtposition-handler.repository.branch_name
  }
  # global secrets
  pagopa-posgw-debtposition-handler-variables_secret = {

  }
  # code_review vars
  pagopa-posgw-debtposition-handler-variables_code_review = {
    danger_github_api_token = "skip"
    sonarcloud_service_conn = var.pagopa-posgw-debtposition-handler.pipeline.sonarcloud.service_connection
    sonarcloud_org          = var.pagopa-posgw-debtposition-handler.pipeline.sonarcloud.org
    sonarcloud_project_key  = var.pagopa-posgw-debtposition-handler.pipeline.sonarcloud.project_key
    sonarcloud_project_name = var.pagopa-posgw-debtposition-handler.pipeline.sonarcloud.project_name
  }
  # code_review secrets
  pagopa-posgw-debtposition-handler-variables_secret_code_review = {
    github_ro_token = module.posgw_prod_secrets.values["posgw-github-packages-read-bot-token"].value
  }
  # deploy vars
  pagopa-posgw-debtposition-handler-variables_deploy = {
    github_connection = data.azuredevops_serviceendpoint_github.github_rw.service_endpoint_name

    # acr section
    k8s_image_repository_name           = replace(var.pagopa-posgw-debtposition-handler.repository.name, "-", "")
    dev_container_registry_service_conn = data.azuredevops_serviceendpoint_azurecr.dev_ita_workload_identity.id
    dev_container_registry_name         = data.azuredevops_serviceendpoint_azurecr.dev_ita_workload_identity.service_endpoint_name
    # uat_container_registry_service_conn  = data.azuredevops_serviceendpoint_azurecr.uat_ita_workload_identity.id
    # uat_container_registry_name          = data.azuredevops_serviceendpoint_azurecr.uat_ita_workload_identity.service_endpoint_name
    # prod_container_registry_service_conn = data.azuredevops_serviceendpoint_azurecr.prod_ita_workload_identity.id
    # prod_container_registry_name         = data.azuredevops_serviceendpoint_azurecr.prod_ita_workload_identity.service_endpoint_name

    # aks section
    dev_kubernetes_service_conn = azuredevops_serviceendpoint_kubernetes.aks_dev.id
    # uat_kubernetes_service_conn  = azuredevops_serviceendpoint_kubernetes.aks_uat.id
    # prod_kubernetes_service_conn = azuredevops_serviceendpoint_kubernetes.aks_prod.id

    dev_container_namespace = "pagopaditncoreacr.azurecr.io"
    # uat_container_namespace  = "pagopauitncoreacr.azurecr.io"
    # prod_container_namespace = "pagopapitncoreacr.azurecr.io"

  }
  # deploy secrets
  pagopa-posgw-debtposition-handler-variables_secret_deploy = {
    git_mail                         = module.secrets.values["azure-devops-github-EMAIL"].value
    git_username                     = module.secrets.values["azure-devops-github-USERNAME"].value
    tenant_id                        = data.azurerm_client_config.current.tenant_id
    github_ro_token                  = module.posgw_prod_secrets.values["posgw-github-packages-read-bot-token"].value
    debtposition_handler_api_key_dev = module.posgw_dev_secrets.values["debtposition-handler-apim-subscription-key"].value
  }
}

module "pagopa-posgw-debtposition-handler_code_review" {
  source = "git::https://github.com/pagopa/azuredevops-tf-modules.git//azuredevops_build_definition_code_review?ref=v5.1.1"
  count  = var.pagopa-posgw-debtposition-handler.pipeline.enable_code_review == true ? 1 : 0

  project_id                   = data.azuredevops_project.project.id
  repository                   = var.pagopa-posgw-debtposition-handler.repository
  github_service_connection_id = data.azuredevops_serviceendpoint_github.github_pr.service_endpoint_id
  path                         = "${local.domain}\\pagopa-posgw-debtposition-handler"
  ci_trigger_use_yaml          = true

  variables = merge(
    local.pagopa-posgw-debtposition-handler-variables,
    local.pagopa-posgw-debtposition-handler-variables_code_review,
  )

  variables_secret = merge(
    local.pagopa-posgw-debtposition-handler-variables_secret,
    local.pagopa-posgw-debtposition-handler-variables_secret_code_review,
  )

  service_connection_ids_authorization = [
    data.azuredevops_serviceendpoint_github.github_ro.id,
    local.azuredevops_serviceendpoint_sonarcloud_id
  ]
}

module "pagopa-posgw-debtposition-handler_deploy" {
  source = "git::https://github.com/pagopa/azuredevops-tf-modules.git//azuredevops_build_definition_deploy?ref=v4.2.1"
  count  = var.pagopa-posgw-debtposition-handler.pipeline.enable_deploy == true ? 1 : 0

  project_id                   = data.azuredevops_project.project.id
  repository                   = var.pagopa-posgw-debtposition-handler.repository
  github_service_connection_id = data.azuredevops_serviceendpoint_github.github_rw.service_endpoint_id
  path                         = "${local.domain}\\pagopa-posgw-debtposition-handler"

  variables = merge(
    local.pagopa-posgw-debtposition-handler-variables,
    local.pagopa-posgw-debtposition-handler-variables_deploy,
  )

  variables_secret = merge(
    local.pagopa-posgw-debtposition-handler-variables_secret,
    local.pagopa-posgw-debtposition-handler-variables_secret_deploy,
  )

  service_connection_ids_authorization = [
    data.azuredevops_serviceendpoint_github.github_ro.id,
    data.azuredevops_serviceendpoint_azurecr.dev_ita_workload_identity.id,
    # data.azuredevops_serviceendpoint_azurecr.uat_ita_workload_identity.id,
    # data.azuredevops_serviceendpoint_azurecr.prod_ita_workload_identity.id,
    data.azuredevops_serviceendpoint_azurerm.dev.id,
    # data.azuredevops_serviceendpoint_azurerm.uat.id,
    # data.azuredevops_serviceendpoint_azurerm.prod.id,
  ]
}
