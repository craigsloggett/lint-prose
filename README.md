# lint-prose

A composite action for linting prose with [Vale](https://vale.sh).

The action lints the tracked files of the repository. A repository with a
`.vale.ini` at its root keeps that configuration. Any other repository is linted
with the [Plain](https://github.com/craigsloggett/vale-plain) package, so it can
omit Vale configuration.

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

An error-level alert fails the step. Vale reports warnings and suggestions
without failing it.

To turn off a rule or change a setting, add a `.vale.ini` that loads the
package and overrides it:

```ini
StylesPath = .vale
Packages = https://github.com/craigsloggett/vale-plain/releases/latest/download/Plain.zip

[*.md]
Plain.Semicolon = NO
```

## Inputs

| Input          | Required | Default                                                                          | Description                                                          |
| -------------- | -------- | -------------------------------------------------------------------------------- | -------------------------------------------------------------------- |
| `vale-version` | No       | `3.32.0`                                                                         | The version of Vale to use.                                          |
| `package`      | No       | `https://github.com/craigsloggett/vale-plain/releases/latest/download/Plain.zip` | The Vale package to lint with in a repository without a `.vale.ini`. |

## Outputs

The action doesn't set any outputs.
