# Promotion

## Digest

`ghcr.io/daria-korotych/catshop-labs@sha256:5a60aeabba4de9b9998a950c3cfb97334a141e4d5a09b81b338305bf52846f56`

Built once from commit `817b0de`, resolved once by the `resolve` job, and handed to both deploy jobs. Neither deploy job builds or pulls by tag.

## Deployments

From the Environments page, both from the same run and the same digest:

- integration — deployment `8671211727`, 18:21 UTC 18 Dec 2026 → https://grizik.tech/Daria-Korotych/integration/
- prod — deployment `8671233694`, 18:22 UTC 18 Dec 2026, after a manual approval → https://grizik.tech/Daria-Korotych/prod/

## Run

- [50359136039](https://github.com/Daria-Korotych/catshop-labs/actions/runs/50359136039) — `workflow_dispatch` on `main` with `clear_space`: edge, integration, prod
- Before it: push run [50358809877](https://github.com/Daria-Korotych/catshop-labs/actions/runs/50358809877) failed on edge with `port is already allocated` (lab 4 still held the port)
