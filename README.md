# Pauhu Regulated Software

Regulated software method: develop software for regulated environments with an AI coding assistant, with traceable evidence. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.dev/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for AI assistants are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Regulated Delivery

[REGULATED-DELIVERY.md](REGULATED-DELIVERY.md) is the longer method for regulated environments, under CC BY 4.0.

## Utensils

Empty templates and checks for the files the method names. Each check prints PASS, FAIL or SKIP and exits 1 only on FAIL. SKIP means the record has no entries yet, so nothing was verified; on an empty template a PASS means there was no record to fail, not that the work was done. A check proves record format and links, not that the method is complete, and it never runs a test or reads a served copy.

- `tasks/`: one task card per request id (`tasks/TEMPLATE.md`).
- `policy/grants.tsv`: each tool grant with its timeout and call cap.
- `tests/`: tests, each naming its task id (`tests/TEMPLATE.md` is a note, not checked).
- `reviews/`: one review per commit with verdict and findings (`reviews/TEMPLATE.md`).
- `merges/`: one merge record per merged commit (`merges/TEMPLATE.md`).
- `checks/check-task-cards.sh`: fails a task card with a blank field or no TASK id.
- `checks/check-grants.sh`: fails a grant with a blank scope or no timeout or call cap.
- `checks/check-task-ids.sh`: fails a test file that names no task id.
- `checks/check-reviews.sh`: fails a review without a SHIP or REVISE verdict, a commit, or with the producer as reviewer.
- `checks/check-merges.sh`: fails a merge record without a SHIP verdict or with a blank field.
- `requests.md`, `requirements.md`, `rules.md`, `spec.md`: templates for the regulated chain (`RQT-` names `REQ-`).
- `approvals/`, `policies/`, `evidence/`: empty folders (`.gitkeep`) for `APR-` records, policy scripts and release evidence.
- `checks/check-chain.sh`: once any request, requirement or record exists, requires the full chain in both directions: spec.md must exist; every requirement is named by a spec section; every spec section names a requirement and a policy and has a test; every policy is named by a spec section; every test names a spec section and is named by an approval; every request is named by at least one requirement; every approval names a commit and passing tests; every approval with release intent (an `Intent:` line of `release`, or no `Intent:` line) is named by a release evidence record; every release evidence names its approval. Also fails a missing link target, a repeated id, a commit mismatch or a path outside the repo. Filenames with spaces are handled; a filename containing a newline in approvals/, policies/, tests/ or evidence/ fails with an explicit line. Record formats are in the header of the script. Nothing proves the records are true. Empty templates: SKIP.
- `checks/check-change-size.sh`: fails a merge record whose changed logic lines are missing or above the size limit.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
