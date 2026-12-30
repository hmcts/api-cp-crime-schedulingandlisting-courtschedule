api_mgmt_rg   = "rg-sps-platform-prod"
api_mgmt_name = "sps-api-mgmt-prod"

apim_product = {
  name                          = "cp-crime-schedulingandlisting"
  subscription_required         = true
  subscriptions_limit           = 20
  approval_required             = false
  published                     = true
  product_access_control_groups = ["developers", "administrators", "guests"]
}

entra_tenant_id = "0d0315f6-3c04-4edb-ac37-b05f580cc122"
entra_client_id = "19cdaed5-deb7-4e62-ac00-596fccee972d"

apis = {
  courtschedule = {
    openapi_spec_path = "../../src/main/resources/openapi/openapi-spec.yml"
    display_name      = "Crime Scheduling and Listing Schedule API (slc)"
    path              = "amp/slc"
    service_host      = "ccp-marketplace.prd.lv.cjscp"
    service_path      = "/slc"
    revision          = "1"
    required_roles    = ["app.read"]
  }
}

# Swap the consumer's prod token for a CP live token before calling prd, which trusts CP live tokens only.
token_exchange = {
  tenant_id = "77f54315-6dde-4fe7-9e17-74762c3eb096" # CP live (mpd), serves prd
  audience  = "c792786f-f859-48c8-b4c3-8399fdc8ab1c" # spn_amp_api_slc_publisher (mpd)
  clients = {
    amp-test-external-client = {
      amp_client_id_ext_entra = "d932c612-2739-4852-911d-d02bec443e2a" # prod
      amp_client_id_cnp_entra = "c646f422-3667-4e7b-b21d-093a6c73c207"
      cp_access_app_name      = "amp-cpaccess-consumer-prod"
    }
  }
  # No per-client subscriptions here yet. Add consumers and subscription_key_vault_name, give clients
  # their keys, then remove this line.
  require_own_key = false
  # Live directory: never forward an unmapped consumer's prod token to prd; answer 403 instead.
  reject_unmapped = true
}
