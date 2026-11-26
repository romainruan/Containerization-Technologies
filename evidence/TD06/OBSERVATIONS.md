# TD06 observations

Observed 2026-11-26 on Docker Engine 29.9.2.

P remains the active local API image:
`ghcr.io/romainruan/containerization-technologies/delivery-api@sha256:a9060e3342a0f5468f02655286015e177d4fd5f711f28796a9f41ed7be284b22`.
`release.env` names P. No `deploy/state/current-image` has been initialized.
The mutable-tag rejection and baseline outputs are retained in this directory.

## CI run and candidate

Run
[45808168314](https://github.com/romainruan/Containerization-Technologies/actions/runs/45808168314)
completed successfully for source
`5d1972a0fdf0bde9fce976f039980a9dc07ec743`, as recorded in `ci-run.json` and
`release-source.txt`. Its release artifact is under `ci/`; the artifact
checksums pass. The filtered CI report has zero fixed High/Critical rows, which
is not a full vulnerability inventory.

The run published digest
`ghcr.io/romainruan/containerization-technologies/delivery-api@sha256:726d0656bf4b642e490a4c7dc7b6f3421c139fa73111b3cf328fe036c2d6b0e1`
from that source, as recorded in `candidate.txt`. That source used an
`apt-get upgrade` workaround instead of an instructor-approved fixed,
digest-pinned base. Treat this run and digest as historical only; they are not
the final TD06 candidate and must not be promoted.

The digest was pulled locally before the approval gate was noticed, but was
never run or deployed; it has since been removed from the local Docker image
store. The temporary Docker login was cleared and the added `read:packages`
scope was removed.

## Current pinned-base run

Run
[45813451611](https://github.com/romainruan/Containerization-Technologies/actions/runs/45813451611)
for source `b2b63069d38e204318955187474f4bb714671011` passed validation and
build/publish, then failed the fixed High/Critical scan. Artifact upload was
skipped. No scan-passing release artifact exists for this source.

## Still blocked

No instructor-approved replacement base digest has been provided, so a
compliant candidate and its TD05 scan are still needed. `APPROVAL.md` records
BLOCKED; an authorized reviewer must approve the exact new D and name P as the
rollback target. The local service remains on P, and no deployment,
smoke/regression promotion check, safe-regression test, or rollback has been
performed. Do not substitute expected outputs for actual evidence.
