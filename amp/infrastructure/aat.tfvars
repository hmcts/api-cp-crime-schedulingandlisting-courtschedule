api_mgmt_rg   = "rg-sps-platform-aat"
api_mgmt_name = "sps-api-mgmt-aat"

apim_product = {
  name                          = "cp-crime-schedulingandlisting"
  subscription_required         = true
  subscriptions_limit           = 20
  approval_required             = false
  published                     = true
  product_access_control_groups = ["developers", "administrators", "guests"]
}

entra_tenant_id = "db827888-77df-4707-b3d9-24a3dfe32889"
entra_client_id = "26b2922f-61a8-4cee-b4ba-d0d7aba215ad"

apis = {
  courtschedule = {
    openapi_spec_path = "../../src/main/resources/openapi/openapi-spec.yml"
    display_name      = "Crime Scheduling and Listing Schedule API (slc)"
    path              = "amp/slc"
    service_host      = "ccp-marketplace.prp.lv.cjscp"
    service_path      = "/slc"
    revision          = "1"
    required_roles    = ["app.read"]
  }
}

# Swap the consumer's stg token for a CP live token before calling prp, which trusts CP live tokens only.
token_exchange = {
  tenant_id = "77f54315-6dde-4fe7-9e17-74762c3eb096" # CP live (mpd), serves prp
  audience  = "c792786f-f859-48c8-b4c3-8399fdc8ab1c" # spn_amp_api_slc_publisher (mpd)
  # "<external consumer client ID>" = "<backend-access app client ID>"
  client_map = {
    "e5b947ce-a761-4373-a437-2e21447d4808" = "ef4a0734-74dc-463f-80e0-a960cac8054b" # amp-test-external-client (stg) => amp-cpaccess-consumer-aat
  }
  # Live directory: never forward an unmapped consumer's stg token to prp; answer 403 instead.
  reject_unmapped = true
}
