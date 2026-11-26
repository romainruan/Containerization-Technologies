# TD04 - Proxy fault exercise (assessment incomplete)

**Status: BLOCKED for the required incident exercise.** The exercise below was
created by changing the proxy upstream locally; no partner or instructor
introduced the fault, and it was not a naturally observed incident. The TD04
instructions require a partner/instructor-introduced fault or, when working
alone, a genuine observed failure. Do not present this exercise as satisfying
that requirement. The recorded curl result is `000`, not the expected HTTP 502.
Use these files only as supplemental diagnostic practice until a qualifying
incident is observed and recorded.

The known-good proxy definition was unchanged at revision
`d7e52911b12da69892c61e2549614b3f44e30b22`. The API digest remained
`ghcr.io/romainruan/containerization-technologies/delivery-api@sha256:a9060e3342a0f5468f02655286015e177d4fd5f711f28796a9f41ed7be284b22`.

## Local diagnostic exercise

I changed only `nginx/nginx.conf`: the variable upstream changed from
`delivery-api:8000` to the unused port `delivery-api:8001`, then recreated only
the proxy service. The first request to `/healthz` returned `000`; no HTTP response was recorded.

The competing explanations were an API failure, PostgreSQL failure, or proxy
configuration failure. `incident-api-health.txt` and
`incident-api-readyz.txt` both returned healthy responses, and
`incident-postgres-ready.txt` reported accepting connections. Therefore API and
database availability were ruled out. `proxy-diff.txt` isolated the changed
proxy upstream line as the supported cause.

The proxy and API log evidence is retained in `incident-proxy-logs.txt`,
`incident-api-logs.txt`, `incident-ps.txt`, `incident-status.txt`, and
`incident-nginx.failed.conf`.

## Local repair

I restored only the upstream port to `8000` and recreated the proxy service.
The replay returned `/healthz` 200, `/readyz` 200 with PostgreSQL ready,
`/version` 200 with the digest-linked application, and the loopback port
`127.0.0.1:8080`. `ps-final.txt` shows all three services healthy.

The repair does not test TLS, external network exposure, load, or a real API
container failure. It proves one proxy misconfiguration and its bounded repair.
