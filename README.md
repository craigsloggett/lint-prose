# lint-prose

A composite action for linting prose with [Vale](https://vale.sh).

## Usage

```yaml
name: Lint

on: pull_request

permissions:
  contents: read

jobs:
  vale:
    name: Prose
    runs-on: ubuntu-24.04
    steps:
      - name: Checkout
        uses: actions/checkout@v7

      - name: Lint Prose
        uses: craigsloggett/lint-prose@v1
```

## Inputs

| Input      | Required | Default                    | Description                              |
| ---------- | -------- | -------------------------- | ---------------------------------------- |
| `my-input` | No       | `The default description.` | The input this composite action accepts. |

## Outputs

| Output      | Description                                |
| ----------- | ------------------------------------------ |
| `my-output` | The output this composite action produces. |
