# TD02 – Observations

**Goal:** build the delivery API image, prove which commit it comes from, test it, and publish it by immutable digest for TD3.

**Source identity**
- Commit: `0da00f3276c6df7adf4daf46bafa7aed8815e880` (version `0.2.0`)
- Registry image: `ghcr.io/romainruan/containerization-technologies/delivery-api@sha256:a9060e3342a0f5468f02655286015e177d4fd5f711f28796a9f41ed7be284b22` (in `release.env`)

**Image**
- Two stages: the builder installs hash-locked dependencies; the runtime copies only those and the API files.
- Non-root UID/GID 10001, port 8000, OCI labels, exec-form Gunicorn, bounded health check.
- `GIT_SHA` and `APP_VERSION` are also set with `ENV`, because the app reads them from the environment. Without it, `/version` returned `unknown` (found and fixed).

**Cache:** same source built twice: 5 `CACHED` steps in the first build, 9 in the second, because the inputs were unchanged.

**HTTP results (local image and digest image identical)**
- `/healthz`: 200
- `/version`: 200, git_sha `0da00f32…`
- `/readyz`: 503 (PostgreSQL absent until TD3)

**Registry:** pushed to a private GHCR package and pulled back by digest. The first push failed with `denied` (token permissions); it succeeded after fixing the scopes.

**Identity check:** the OCI revision labels and `/version` for both runs all show the same SHA.

**Gates:** all passed, none BLOCKED.

**Cleanup:** only the `td02-api` container was removed; image, logs and evidence kept.