# Acme Health — CGE-P Capstone

## Overview

A SOC 2-aligned GRC engineering implementation for Acme Health's Patient Intake API, addressing five of the eight identified security gaps through four integrated layers:

- Terraform compliance baseline.
- OPA/Rego policy enforcement.
- GitHub Actions signed evidence pipeline.
- OSCAL control documentation.

## Prerequisites

- AWS CLI v2 with authorized access to the deployed environment.
- Terraform (1.16.5 used in CI).
- OPA and Conftest.
- Cosign and jq.
- Compliance Trestle (5.2.2).
- Git, Bash, Make, curl and Python 3.

## Setup

```bash
git clone https://github.com/sirchiles/cgep-capstone.git
cd cgep-capstone

export AWS_PROFILE=default
eval "$(aws configure export-credentials --profile "$AWS_PROFILE" --format env)"

aws sts get-caller-identity
terraform -chdir=terraform init
```

The infrastructure is already deployed. The Terraform backend references the existing AWS sandbox. Verification requires authorized access to the relevant resources.

Monitoring resources require initial Terraform provisioning using an authorized local AWS identity because the CI/CD deployment role lacks monitoring resource management permissions.

To configure alert delivery, create an email subscription to the `acme-health-intake-compliance-alerts` topic in the AWS SNS console and confirm the subscription through the recipient's email. The subscription is managed outside Terraform to avoid committing personal contact information.

## Verification

### 1. Application smoke test

```bash
make test AWS_PROFILE=default
```

Expected result: a submission ID and `"status": "received"`.

### 2. Policy tests

```bash
opa test -v policies/
```

Expected result: 15/15 tests passed.

### 3. Pipeline execution

- [Green PR #1](https://github.com/sirchiles/cgep-capstone/pull/1) — Policy checks passed and changes merged.
- [Red PR #2](https://github.com/sirchiles/cgep-capstone/pull/2) — GAP-01 violation detected and merge blocked.
- [GitHub Actions](https://github.com/sirchiles/cgep-capstone/actions) — Pipeline execution history.

### 4. Signed evidence

Verify the successful deployment and rejected change:

```bash
bash scripts/verify-evidence.sh 49027015426 1 acme-health-intake-grc-evidence-vault-e92f0de1

bash scripts/verify-evidence.sh 49031603213 1 acme-health-intake-grc-evidence-vault-e92f0de1
```

Expected result: `CHAIN INTACT` for both runs, confirming integrity, authenticity, and active Object Lock retention.

### 5. OSCAL validation

Initialize a local Trestle workspace:

```bash
mkdir -p .trestle-work
cd .trestle-work
trestle init

mkdir -p component-definitions/patient-intake
mkdir -p profiles/cge-p-minimum

cp ../oscal/components/patient-intake.json \
  component-definitions/patient-intake/component-definition.json

cp ../oscal/profiles/cge-p-minimum.json \
  profiles/cge-p-minimum/profile.json

trestle validate -f component-definitions/patient-intake/component-definition.json
trestle validate -f profiles/cge-p-minimum/profile.json

cd ..
```

Expected result: both OSCAL documents pass validation.

### 6. Continuous monitoring

```bash
bash test/monitoring.sh
```

Expected result: all three CC6.7 detection tests pass.

This test requires deployed infrastructure, initialized Terraform state, and authorized AWS CLI access. It verifies event-pattern matching, not end-to-end alert delivery.

## Documentation

- [WRITEUP.md](WRITEUP.md) — Framework selection, design decisions and trade-offs.
- [COMPLIANCE.md](COMPLIANCE.md) — Control-to-implementation mapping.
- [Policy documentation](policies/README.md) — Policy coverage and limitations.

## License

MIT. Derived from the [CGE-P Capstone Starter](https://github.com/GRCEngClub/cgep-app-starter).