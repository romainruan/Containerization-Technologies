# Use Case: School Equipment Inventory

## Problem

A school laboratory needs a simple way to keep track of its IT equipment. Staff
should be able to register and look up inventory items, while the service
remains traceable, recoverable, and operated with limited exposure.

## Users

- **Laboratory staff:** register and look up equipment.
- **IT operator:** operate the service, preserve its data, and investigate
  failures.
- **Reviewer:** verify which source revision produced a release and whether it
  is safe to promote.

## Scope of the existing application

This project adapts the supplied Flask API to represent inventory items. An
item's `name` can contain a synthetic equipment identifier, for example:

- `PC-LAB-042`
- `PROJECTOR-A3`
- `SCREEN-LAB-12`

The API currently supports creating an item with `POST /api/items`, listing
items with `GET /api/items`, and retrieving an item by ID with
`GET /api/items/<id>`. The current data model stores item names; it does not
provide dedicated fields for serial numbers, locations, owners, or equipment
status. This is a small demonstration of inventory handling, not a complete
inventory-management product.

## Request and data flow

1. A user sends an HTTP request to the Nginx proxy.
2. Nginx forwards the request to the Flask API over a private Docker network.
3. The API reads or writes item records in PostgreSQL over the private data
   network.
4. PostgreSQL stores records in a named Docker volume so that data can survive
   API or database container replacement.

Only the proxy publishes a host port, bound to `127.0.0.1`. The API and
PostgreSQL do not publish host ports.

## Operational requirements demonstrated

- Identify the API image by its immutable registry digest and source Git SHA.
- Check API health, dependency readiness, and reported version.
- Preserve inventory records when replacing the API container.
- Create a checksummed database backup and test restoration into a disposable
  target.
- Restrict API and proxy privileges and verify that prohibited filesystem
  writes fail.
- Generate an SBOM and vulnerability report for the exact scanned image.
- Validate a release before requesting independent approval or deployment.

## Relationship to the six labs

- **TD01:** container lifecycle and loopback-only port publishing.
- **TD02:** API image build, source identity, HTTP checks, and registry digest.
- **TD03:** private API/database networking, persistent storage, backup, and
  restore.
- **TD04:** proxy troubleshooting and bounded repair.
- **TD05:** runtime hardening, SBOM, vulnerability scan, and risk triage.
- **TD06:** CI release candidate, independent approval, digest-based
  deployment, and rollback process.

## Demonstration example

Use synthetic data only. For example, register an item with:

```json
{"name": "PC-LAB-042"}