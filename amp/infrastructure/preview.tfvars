api_mgmt_rg   = "rg-sps-platform-preview"
api_mgmt_name = "sps-api-mgmt-preview"

apim_product = {
  name                          = "cp-crime-schedulingandlisting"
  subscription_required         = true
  subscriptions_limit           = 20
  approval_required             = false
  published                     = true
  product_access_control_groups = ["developers", "administrators", "guests"]
}

# Same stg tenant and audience the SIT /slc pod trusts, so a token APIM accepts also passes the pod.
entra_tenant_id = "db827888-77df-4707-b3d9-24a3dfe32889"
entra_client_id = "26b2922f-61a8-4cee-b4ba-d0d7aba215ad"

# Tests the new SIT private endpoint, which reaches the /slc pod on the oauth gateway.
apis = {
  courtschedule = {
    openapi_spec_path = "../../src/main/resources/openapi/openapi-spec.yml"
    display_name      = "Crime Scheduling and Listing Schedule API (slc)"
    path              = "amp/slc"
    service_host      = "ccp-marketplace.sit.nl.cjscp"
    service_path      = "/slc"
    revision          = "1"
    required_roles    = ["app.read"]
  }
}

# Swap the consumer's stg token for a CP token before calling SIT.
token_exchange = {
  tenant_id = "e2995d11-9947-4e78-9de6-d44e0603518e" # CP nonlive (mdv), serves SIT
  audience  = "b69a4519-354b-481b-88a5-65ab7c83273e" # spn_amp_api_slc_publisher (mdv)
  clients = {
    amp-test-external-client = {
      amp_client_id_ext_entra = "e5b947ce-a761-4373-a437-2e21447d4808" # stg
      amp_client_id_cnp_entra = "7b4c0825-444b-42fd-a2a1-08316b566194"
      cp_access_app_name      = "amp-cpaccess-consumer-preview"
    }
  }
  # No per-client subscriptions here yet. Add consumers and subscription_key_vault_name, give clients
  # their keys, then remove this line.
  require_own_key = false
}
