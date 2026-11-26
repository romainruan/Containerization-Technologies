# TD03 - Observations

## Private reachability

The working containers belong only to private Docker networks. `ports.txt`
records empty host port bindings for both PostgreSQL and the API. The API
connected to `delivery-api:8000` and reached PostgreSQL through the private
Docker network. `readyz.txt` records HTTP 200 with
`{"dependency":"postgres","status":"ready"}`.

## Persistence

Before container replacement, `persistence-before.txt` recorded SQL item ID 4
and API item ID 5. After replacement, `persistence-after.txt` showed the same
records and the container IDs changed. This is evidence of named-volume
persistence: replacing containers does not remove data stored in
`td03-postgres-data`.

## Recovery

`backup.sh` created `backups/td03.dump`, listed the custom-format archive and
recorded SHA-256 `d9f4cfb7bf266e769b46ec33cb7282eb317e33a6452bc3094e574e00b338d0ea`
in `backup.sha256`. `restore.sh` verified that
checksum, restored the dump into a separate container and a disposable named
volume with `--network none`, and queried the synthetic records successfully.
The working PostgreSQL container remained available and unchanged after the
restore test.

This proves recovery of the captured synthetic records only. It does not prove
recovery of later writes or establish a complete RPO/RTO disaster-recovery
objective.