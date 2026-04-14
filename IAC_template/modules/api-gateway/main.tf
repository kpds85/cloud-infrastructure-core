# -----------------------------------------------------------------------------
# API Gateway Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Expose REST endpoints for client applications.
#   - Enforce authentication via JWT tokens issued by Azure AD.
#
# Responsibilities:
#   - Create HTTP API Gateway.
#   - Define routes: POST /car/{car_id}/position, GET /car/{car_id}/damage.
#   - Integrate routes with Lambda backend.
#   - Configure JWT Authorizer with Azure AD issuer and audience.
#
# Integration:
#   - Validates JWT tokens before invoking Lambda.
#   - Uses Azure AD OpenID Connect metadata (issuer, JWKS URI).
#   - Ensures only authenticated clients can access backend APIs.