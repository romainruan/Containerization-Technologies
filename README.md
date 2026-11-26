# Your Docker project starter

Application code, tests and version locks are supplied inputs. This checkout
contains the Docker delivery work for TD1–TD5 and the local TD6 release
runbooks/workflow. TD6 promotion still requires a successful GitHub Actions
publication, registry access and an independent reviewer; see
`evidence/TD06/BLOCKED.md` for the observed external gate.

## Start

Extract the starter into a folder you own and open Bash there. Source
`. scripts/course-env.sh` to load the supplied version pins. This helper creates
no containers, networks, passwords or evidence. Use the course Setup page for
Docker checks and Git initialization. Do not change image or dependency locks
merely to bypass a failure.

## What you complete

- TD1–TD5: definitions, runtime checks and observations are in the repository.
- TD6: workflow and exact-digest deployment/rollback scripts are implemented;
  external release, approval and rollback evidence is incomplete while GHCR
  publication is blocked.

The supplied API exposes /healthz, /readyz, /version and /items. Read the app and
tests for the request/response contract. Keep actual outputs and a plain-language
OBSERVATIONS.md in evidence/TD01 through evidence/TD06. There is no browser grade.
Record a failed or blocked check honestly; never replace observations with an
expected answer. The optional smoke helper checks HTTP behavior and does not
build or repair your definitions. The submission scanner checks secrets only.

## Test supplied application code

```bash
python3 -m venv .venv
. .venv/bin/activate
python -m pip install --require-hashes --requirement requirements-dev.txt
python -m pytest -q
```

These app tests do not validate your Dockerfile, Compose or release workflow.
Keep credentials, secrets, backups and local environments out of Git. Only the
proxy may publish a host port, on loopback. Use the course SSH tunnel instructions
for your own remote server. Ask on Discord remotely or Badr on campus.
