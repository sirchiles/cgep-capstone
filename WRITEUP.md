# Acme Health: GRC Engineering Capstone Write-up

## Primary framework

SOC 2 Trust Services Criteria (TSC) was selected as the primary compliance framework to support Acme Health's enterprise customer assurance requirements. Its emphasis on demonstrating control effectiveness over time aligns with the automated compliance enforcement and continuous evidence generation implemented for the Patient Intake API. Although HIPAA and CMMC remain relevant to Acme Health's broader objectives, SOC 2 provides the focus for this initial implementation.

## Control coverage

The implementation addresses five of the eight identified security gaps, prioritizing data protection, network security, and access management. Each selected gap was remediated through Terraform and reinforced through automated policy enforcement to prevent its reintroduction.

| Gap | Remediation | SOC 2 | Terraform | Policy |
|---|---|---|---|---|
| GAP-01 | Customer-managed S3 encryption | CC6.1 | Yes | Yes |
| GAP-02 | Customer-managed DynamoDB encryption | CC6.1 | Yes | Yes |
| GAP-03 | Encrypted S3 connections | CC6.7 | Yes | Yes |
| GAP-04 | S3 workload versioning | A1.2 | Deferred | Deferred |
| GAP-05 | Private Lambda network placement | CC6.6 | Yes | Yes |
| GAP-06 | Lambda resilience and monitoring | CC7.2 | Deferred | Deferred |
| GAP-07 | Least-privilege Lambda permissions | CC6.3 | Yes | Yes |
| GAP-08 | API logging and protection | CC7.2 | Deferred | Deferred |

The remaining gaps were deferred to prioritize a functioning, integrated compliance workflow within the 30-day implementation period.

## Design decisions

The solution integrates four complementary layers to incorporate compliance into the existing engineering workflow without introducing a separate manual compliance process.

- **Terraform:** Establishes a consistent, version-controlled infrastructure baseline, including workload hardening, customer-managed encryption, CloudTrail audit logging, and protected evidence storage.
- **OPA and Conftest:** Automate compliance checks before deployment, reducing reliance on manual configuration reviews.
- **GitHub Actions and Cosign:** Integrate compliance enforcement, deployment, evidence generation, and cryptographic signing into the existing development workflow.
- **OSCAL:** Provides machine-readable traceability between compliance requirements, technical implementations, and supporting evidence. NIST SP 800-53 serves as the underlying catalog with explicit SOC 2 mappings.

The following architectural decisions balance security, operational efficiency, and implementation complexity.

| Decision | Rationale and trade-off |
|---|---|
| AWS region | Retained `us-east-1` for consistency with the existing workload, without introducing regional redundancy. |
| Account architecture | Used a single AWS account to reduce administrative complexity, accepting weaker separation between the workload and its evidence. |
| Evidence protection | Selected S3 Object Lock in GOVERNANCE mode to balance evidence preservation with administrative flexibility. Authorized administrators retain the ability to bypass retention. |
| Evidence retention | Established a 60-day retention period to support implementation and assessment without imposing unnecessary long-term storage commitments. |
| Deployment approval | Enabled automatic deployment following a policy-compliant merge, reducing engineering friction while increasing reliance on automated enforcement. |
| Gap remediation | Combined Terraform and policy enforcement for all five selected gaps to address existing deficiencies and prevent their reintroduction through the deployment pipeline. |

The existing application architecture was retained to minimize disruption. The hardened application passed its smoke test, all 15 policy unit tests passed, and the OSCAL documents passed validation.

## How the pipeline produces evidence

The compliance pipeline evaluates proposed infrastructure changes whenever a pull request is opened or updated. Noncompliant changes are blocked from merging, while compliant changes can proceed to deployment following a merge.

The workflow integrates five principal stages:

1. **Plan:** Generate the proposed infrastructure changes.
2. **Policy Check:** Evaluate the proposed changes against the defined compliance requirements.
3. **Apply:** Deploy the validated configuration following a merge to `main`.
4. **Sign:** Cryptographically sign the generated evidence using Cosign keyless signing.
5. **Upload:** Preserve the signed evidence in the S3 evidence vault.

[Pull Request #1](https://github.com/sirchiles/cgep-capstone/pull/1) demonstrated successful policy evaluation, followed by deployment and evidence preservation in [workflow run 49027015426](https://github.com/sirchiles/cgep-capstone/actions/runs/49027015426).

[Pull Request #2](https://github.com/sirchiles/cgep-capstone/pull/2) demonstrated that reintroducing a compliance violation prevented the proposed changes from merging. Evidence of the rejected change was also signed and preserved.

Both evidence bundles passed verification for integrity, authenticity, and active retention. The successful deployment evidence can be independently verified by an authorized assessor using the repository's evidence verification script and run ID `49027015426`, attempt `1`.

## Trade-offs and what I'd do with another sprint

The implementation prioritizes automation and verifiable evidence over comprehensive control coverage. The single-account architecture, GOVERNANCE retention, and automated deployment model reduce complexity but provide limited administrative separation and depend on trusted repository contributors.

The policy suite validates defined infrastructure configurations rather than comprehensive runtime control effectiveness. Similarly, the signed evidence demonstrates policy evaluation and deployment outcomes but does not independently establish that every security control operates effectively at runtime.

Given another sprint, I would prioritize the remaining workload deficiencies and introduce targeted runtime validation and infrastructure drift detection. I would also evaluate separate evidence custody and independent deployment approval before adopting this architecture in production.

## What I didn't get to

The following gaps remain outstanding:

- **GAP-04:** S3 workload versioning and recovery.
- **GAP-06:** Lambda resilience and monitoring.
- **GAP-08:** API Gateway access logging, throttling, and additional protection.

Independent runtime security testing, continuous drift detection, supplementary security scanning, and independent deployment approval also remain outside the completed scope.

The implementation establishes an automated, evidence-driven foundation for SOC 2 readiness within the defined scope. It does not establish comprehensive SOC 2 compliance or replace a formal assessment.