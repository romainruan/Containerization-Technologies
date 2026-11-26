# TD01 - Observations

The pinned nginx image was run as `td01-web` with the port bound only on
`127.0.0.1`. The normal script default is host port 8080; during this replay
Compose already occupied 8080, so `COURSE_TD01_PORT=18080` was used.

- The original container ID was `f01359eb81d6c178a24f21f748ae86e079ed6739c349491ead7622b1251a25ff`.
- A stop changed its state to `exited`; HTTP then failed because no listening port remained. Restarting kept the same container ID and restored HTTP.
- Removing and recreating the container retained the same image digest but produced a different container ID: `f85af53d93c438aa8fc08c69425398092ec8d069445c73014e21fb2a332fbe8d`.
- `docker port td01-web` showed `127.0.0.1:8080` as the host binding, so the service was not published on all interfaces.
- The container and image lifecycle evidence is recorded in `step1.txt` through `step4.txt`.
- Four actual checks and their exit codes are recorded in `test-cards.txt`.
- `git-sha.txt`, `image-reference.txt`, `image-inspect.txt`, and
  `definition-identity.txt` identify the source and pinned image. The run file
  has a local edit to make its host port overrideable; `git-sha.txt` identifies
  the current HEAD, and the blob hash identifies the exact working-tree script.
- `evidence.sha256` checksums the TD01 evidence files. The targeted submission
  scanner passed without finding a credential or prohibited path.

Stopping changes only the container state. Removing it deletes the writable container layer and requires recreation. The image remains and is reusable.
