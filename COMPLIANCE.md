# Compliance Mapping

**Primary framework:** SOC 2 Trust Services Criteria (TSC).

The following table maps the five remediated compliance gaps to their technical implementations and corresponding NIST SP 800-53 Rev. 5 controls used in OSCAL.

| Gap | SOC 2 | Terraform implementation | Rego policy | OSCAL control |
|---|---|---|---|---|
| GAP-01 | CC6.1 | `hardening.tf` — S3 encryption | `s3_encryption.rego` | SC-28 |
| GAP-02 | CC6.1 | `main.tf` — DynamoDB encryption | `dynamodb_encryption.rego` | SC-28 |
| GAP-03 | CC6.7 | `hardening.tf` — S3 TLS enforcement | `s3_tls.rego` | SC-8 |
| GAP-05 | CC6.6 | `main.tf`, `hardening.tf` — Lambda network isolation | `lambda_vpc.rego` | SC-7 |
| GAP-07 | CC6.3 | `main.tf` — Lambda least privilege | `lambda_iam.rego` | AC-6 |

## Continuous monitoring

SOC 2 CC6.7 / GAP-03 is additionally supported by:

- [terraform/monitoring.tf](terraform/monitoring.tf) — Detects successful deletion of the uploads bucket policy using CloudTrail and EventBridge, with alerts routed through SNS.
- [test/monitoring.sh](test/monitoring.sh) — Verifies detection of successful policy deletion and exclusion of failed requests and unrelated buckets. All three event-pattern tests passed.

This detection supplements preventive TLS enforcement. It does not detect every bucket policy modification or independently verify end-to-end alert delivery.

## Supporting artifacts

- [Terraform baseline](terraform/)
- [Policy suite](policies/)
- [Evidence pipeline](.github/workflows/grc-gate.yml)
- [OSCAL component definition](oscal/components/patient-intake.json)
- [OSCAL control profile](oscal/profiles/cge-p-minimum.json)
- [Evidence verification instructions](README.md)

## Scope limitations

GAP-04, GAP-06 and GAP-08 remain outside the implemented scope. Design decisions, residual risks and deferred work are documented in [WRITEUP.md](WRITEUP.md).

These mappings demonstrate scoped technical control implementations, not comprehensive SOC 2 compliance.