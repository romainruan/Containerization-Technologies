# TD05 vulnerability triage

The exact image is
`ghcr.io/romainruan/containerization-technologies/delivery-api@sha256:a9060e3342a0f5468f02655286015e177d4fd5f711f28796a9f41ed7be284b22`.
Trivy recorded Debian 13.7 OS packages and Python package findings. The full
report contains 61 High findings, no Critical findings, and 8 High findings
with a reported fix. The findings below are examples only and apply to this
historical digest; they remain unresolved in that image and it must not be
promoted.

| Component / finding | Fixed version | Workload reachability | Disposition | Owner | Review date | Residual risk |
|---|---|---|---|---|---|---|
| CVE-2026-109518 / apt and libapt-pkg7.0 | 3.0.4 | Package manager is not an HTTP request path, but package remains in the shipped OS image | Rebuild base/runtime with fixed Debian packages, rescan exact digest | Repository owner | 2026-12-11 | OS compromise remains possible until rebuilt |
| CVE-2026-103111 / libpcre2-8-0 | 10.46-1~deb13u3 | Library is present below the API but direct request reachability is not demonstrated | Rebuild and rescan; temporary exception expires with the review date | Repository owner | 2026-12-11 | Indirect/exploit details remain unverified |
| CVE-2026-85091 / zlib1g | 1:1.3.dfsg...+deb13u1 | Shared OS compression library; no direct application-trigger proof | Rebuild and rescan; do not claim it is unreachable | Repository owner | 2026-12-11 | Exploitability not assessed beyond image inventory |

No finding in this triage is represented as a runtime exploit. The current
hardening controls reduce process and filesystem authority but do not make the
image free of vulnerable OS or Python dependencies.

## Required work remains

The full P report contains 61 High, zero Critical, and 8 High findings with a
reported fix. This file covers only three examples, so per-finding triage and
the required peer challenge are incomplete. Do not describe P as free of
vulnerabilities or promote it without completing the required review.

The package-upgrade rebuild previously used to obtain a passing scan changed
packages from live Debian repositories rather than using a new
instructor-approved fixed base digest. It is excluded from the TD05 remediation
evidence. The pinned base remains unchanged pending an approved replacement.
