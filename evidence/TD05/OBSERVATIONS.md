# TD05 observations

Observed at 2026-11-26 UTC on Docker Engine 29.9.2 and Docker Compose 5.5.0.
The running and scanned API digest is
`ghcr.io/romainruan/containerization-technologies/delivery-api@sha256:a9060e3342a0f5468f02655286015e177d4fd5f711f28796a9f41ed7be284b22`.

The pinned Trivy image `aquasec/trivy:0.73.0` downloaded an updated vulnerability
database on 2026-11-26. The SBOM is CycloneDX and contains 101 components.
The vulnerability report was valid JSON and recorded real findings. Scanner
artifacts pass `scanner-artifacts.sha256`. The SBOM and full vulnerability JSON
are retained for review; they are not silently converted into a zero-risk claim.

The baseline smoke and persistence regression passed. The API runs as UID/GID
10001:10001, the proxy as UID/GID 101, and PostgreSQL steady-state processes
run as UID 70. API and proxy roots are read-only; both drop all capabilities and
set `NoNewPrivs:1`. PostgreSQL retains a writable data volume and root
initialization/runtime exception because the official entrypoint initializes the
named volume and secret before dropping to its server user.

The root diagnostic write to `/app/td05-denied` returned exit code 1 with
`Read-only file system`. The smoke test passed afterward. The password value was
not found in local evidence files. PostgreSQL and API host port bindings remain
empty, while only the proxy publishes `127.0.0.1:8080`.

Triage and review dates are recorded in `TRIAGE.md`. Remaining limitations:
Docker Desktop and the rootful Docker daemon retain daemon-level authority, no
external firewall test is asserted, and the vulnerability scanner does not prove
runtime exploitability.

TD05 is incomplete for assessment: the full P report contains 61 High findings,
no Critical findings, and 8 High findings with a reported fix. `TRIAGE.md`
currently documents three examples only, and the required peer challenge is
outstanding. The later package-upgrade build is not accepted as remediation
evidence because it did not use an instructor-approved fixed base digest.
