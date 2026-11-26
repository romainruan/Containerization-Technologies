# Your Docker project starter

Application code, tests and version locks are supplied inputs. This checkout
contains the Docker delivery work for TD1–TD5 and the TD6 release runbooks.
TD6 production promotion is blocked: the pinned-base scan in
[the latest CI run](https://github.com/romainruan/Containerization-Technologies/actions/runs/45813451611)
found fixed High/Critical findings. An instructor-approved fixed base,
independent approval naming D and P, live deployment checks, and a verified
rollback are still pending. See
`evidence/TD06/OBSERVATIONS.md` for the current gate status.

## Start

Extract the starter into a folder you own and open Bash there. Source
`. scripts/course-env.sh` to load the supplied version pins. This helper creates
no containers, networks, passwords or evidence. Use the course Setup page for
Docker checks and Git initialization. Do not change image or dependency locks
merely to bypass a failure.

## What you complete

- TD1–TD5: definitions and runtime checks are implemented; their observations
  are kept under `evidence/`.
- TD6: workflow and exact-digest deployment/rollback scripts are implemented;
  final candidate, approval, deployment, regression and rollback evidence
  remain incomplete.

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
