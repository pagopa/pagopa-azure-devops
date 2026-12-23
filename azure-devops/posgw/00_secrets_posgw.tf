module "posgw_dev_secrets" {

  providers = {
    azurerm = azurerm.dev
  }

  source = "git::https://github.com/pagopa/terraform-azurerm-v3.git//key_vault_secrets_query?ref=v7.30.0"

  resource_group = local.dev_posgw_key_vault_resource_group
  key_vault_name = local.dev_posgw_key_vault_name

  secrets = [
    "pagopa-d-itn-dev-aks-azure-devops-sa-token",
    "pagopa-d-itn-dev-aks-azure-devops-sa-cacrt",
    "pagopa-d-itn-dev-aks-apiserver-url",
    "debtposition-handler-apim-subscription-key",
    "transactions-handler-apim-subscription-key"
  ]
}

module "posgw_prod_secrets" {

  providers = {
    azurerm = azurerm.prod
  }

  source = "git::https://github.com/pagopa/terraform-azurerm-v3.git//key_vault_secrets_query?ref=v7.30.0"

  resource_group = local.prod_posgw_key_vault_resource_group
  key_vault_name = local.prod_posgw_key_vault_name

  secrets = [
    "posgw-github-packages-read-bot-token"
  ]
}
