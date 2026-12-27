# Contributors

## Core Team

| Name | GitHub | Role |
|------|--------|------|
| frittlechasm | [@frittlechasm](https://github.com/frittlechasm) | Creator & maintainer |

To be listed here, mention it in your pull request.

## How to Contribute

- Report bugs in an issue describing the problem, your OS, shell version, and whether you use `git`, `jj`, or both.
- Request features in an issue with the `enhancement` label.
- Fork the repo, make your changes in a branch, and open a PR against `main`.

Please keep pull requests focused on a single change. For larger changes, open an issue first to discuss the approach.

### Guidelines

- Keep the CLI in one Bash 3.2-compatible script. Keep `jj`, `fd` or `fdfind`, and `realpath` optional.
- Run `./tests/run` after changes. Review affected snapshots in `tests/fixtures/` when changing CLI output.
- Test against both macOS and Linux before submitting.
- Follow the existing code style and keep the output format consistent.
