api_mgmt_rg   = "rg-sps-platform-sbox"
api_mgmt_name = "sps-api-mgmt-sbox"

# Consumer subscription keys (subscriptions.tf). This repo owns the shared amp-subscriptions
# APIM user for sps-api-mgmt-sbox; other API repos look it up instead of creating it.
subscription_key_vault_name = "kvspsplatformsbox"
create_subscription_user    = true

apim_product = {
  name                          = "cp-crime-schedulingandlisting"
  subscription_required         = true
  subscriptions_limit           = 20
  approval_required             = false
  published                     = true
  product_access_control_groups = ["developers", "administrators", "guests"]
}

entra_tenant_id = "d44f885c-4fac-47bf-afde-d7d861ec4d7b"
entra_client_id = "62c634e3-f807-44a1-9c95-8ec7460cf514"

apis = {
  courtschedule = {
    openapi_spec_path = "../../src/main/resources/openapi/openapi-spec.yml"
    display_name      = "Crime Scheduling and Listing Schedule API (slc)"
    path              = "amp/slc"
    service_host      = "ccp-marketplace.dev.nl.cjscp"
    service_path      = "/slc"
    revision          = "1"
    required_roles    = ["app.read"]
    # Pre-filled Authorization and Accept boxes in the portal's Try it (see apis.tf).
    try_it_auth_headers = true
    # One API-scoped subscription per consumer, key stored in kvspsplatformsbox.
    consumers = ["amp-test-external-client", "amp-hmpps-client", "amp-case-readiness-client"]
  }
}

# Lets clients get a token with their own credentials in the sandbox portal (see entra-token.tf).
entra_token_helper = {
  app_insights_logger_name = "sps-api-mgmt-sbox-logger"
}

# CP token exchange (API Marketplace token translation POC). APIM swaps the external token for a
# CP token for the consumer's CP-access app. Values match AUTH_CP_TENANT_ID / AUTH_CP_AUDIENCE in
# SLC's dev config (cp-vp-aks-deploy). Needs the identity from shared-platform-services-infra.
token_exchange = {
  tenant_id = "e2995d11-9947-4e78-9de6-d44e0603518e" # CP nonlive (mdv)
  audience  = "b69a4519-354b-481b-88a5-65ab7c83273e" # spn_amp_api_slc_publisher (mdv)
  clients = {
    amp-test-external-client = {
      amp_client_id_ext_entra = "378a2954-c99b-4f8d-a35b-e0e70ecd3ea5"
      amp_client_id_cnp_entra = "6e2b811a-29f0-40a3-9af8-2ad42c62d0cd"
      cp_access_app_name      = "amp-cpaccess-consumer-poc-sbox"
    }
    amp-hmpps-client = {
      amp_client_id_ext_entra = "e00d965d-b6f6-4e9a-8310-a45d3afd35ff"
      amp_client_id_cnp_entra = "8907e6a8-bde5-471b-bbf4-5116e51e503e"
      cp_access_app_name      = "amp-cpaccess-hmpps-sbox"
    }
    amp-case-readiness-client = {
      amp_client_id_ext_entra = "2b567a2d-4fc6-408f-afbe-ee11b93bf5cd"
      amp_client_id_cnp_entra = "f89ec8a4-edfe-4d82-9b2a-c014077cae37"
      cp_access_app_name      = "amp-cpaccess-case-readiness-sbox"
    }
  }
  # Every client must call with its own subscription key (see consumers above), otherwise it gets 403.
  require_own_key = true
}
