# Concurrency · what was cancelled

Group `${{ github.workflow }}-${{ github.ref }}`; `cancel-in-progress` is true only for `pull_request` runs.

Three pushes to `lab-03` within 30 seconds (`a54214a`, `a04275c`, `82c2a46`), with PR #3 open:

- **Cancelled:** pull request run [48094139570](https://github.com/Daria-Korotych/catshop-labs/actions/runs/48094139570) (`a54214a`), stopped in the middle of `build / image` by the newer pull request run [48094228610](https://github.com/Daria-Korotych/catshop-labs/actions/runs/48094228610) (`82c2a46`), which went green.
- **Why that was safe:** a pull request run only builds the image and never pushes it, so cancelling it leaves nothing half-published. Its result was out of date anyway: the branch already had a newer commit.
- **Where it would not be safe:** a push run publishes the image and then runs QA on it. Cancelling it between the two would leave an image in the registry that QA never checked, so push runs are never cancelled. Push run [48094123782](https://github.com/Daria-Korotych/catshop-labs/actions/runs/48094123782) (`a54214a`) finished green.
- **One surprise:** push run [48094213057](https://github.com/Daria-Korotych/catshop-labs/actions/runs/48094213057) (`a04275c`) also shows as cancelled, even with `cancel-in-progress: false`. It never started a job. A group holds one running run and at most one waiting run, and a newer waiting run replaces the older one. `82c2a46` replaced it, and its push run [48094219726](https://github.com/Daria-Korotych/catshop-labs/actions/runs/48094219726) published and passed QA. This was safe because `82c2a46` contains `a04275c`.
