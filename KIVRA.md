# Kivra copy of erlang-ci

Fork of Taure/erlang-ci. Kivra's GitHub Actions allowlist does not include Taure/*, so Kivra repos call this copy.

## Differences from upstream

- `action.yml`: inline SSH setup instead of `webfactory/ssh-agent` (not on the allowlist).
- `.github/workflows/ci.yml`: every self reference is `kivra/erlang-ci[/x]@<full sha> # kivra-pin`, so what runs is fixed. Upstream uses a floating `@main`.
- `scripts/pin-self-refs.sh`, `scripts/check-self-refs.sh`: rewrite and check those pins.
- `.github/CODEOWNERS`: `@kivra/product-platform`.
- `ci.yml`: the dependency-submission job is removed (erlef/rebar3-dependency-submission is not on the org allowlist, and one disallowed action fails the whole workflow at startup); the input is kept and ignored.
- `ci.yml`: the summary job is removed. A job asking for `pull-requests: write` makes GitHub fail every caller that grants only `contents: read` at startup with 0 jobs, even when `enable-summary` is false. `enable-summary` is kept and ignored.
- `ci.yml`: the suppression guard checkout keeps credentials, so its `git fetch origin <base>` works in private repos (upstream fails with `could not read Username`).
- Mutation testing stays off in CI: run it locally.

## Calling it

```yaml
jobs:
  ci:
    uses: kivra/erlang-ci/.github/workflows/ci.yml@<sha> # v2.3.2-kivra.1
    secrets:
      ssh-key: ${{ secrets.SSH_KEY }}
    with:
      otp-version: '29'
      enable-mutate: false
      enable-summary: false
```

## Releasing a new upstream version

1. `git fetch upstream --tags`, branch from the upstream tag, re-apply the differences above.
2. Commit the action code (everything except `ci.yml` pins) and push. Note its sha.
3. `bash scripts/pin-self-refs.sh <that sha>` and commit only `ci.yml`. The composite actions at the two commits are identical.
4. Open a PR, merge, tag `vX.Y.Z-kivra.N` on the merge commit (tag ruleset makes tags immutable).
