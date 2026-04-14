# -----------------------------------------------------------------------------
# Environment-Specific Values
# -----------------------------------------------------------------------------
# Purpose:
#   - Provide concrete values for variables defined in variables.tf.
#
# Examples:
#   - dev: small DB instance, low-cost Lambda memory.
#   - test: medium DB instance, scaled Lambda.
#   - prod: production-grade DB instance, high-availability Lambda.
#
# Notes:
#   - Sensitive values (DB password) are not stored here, but in Secrets Manager.