# Reviewing SirPlease updates

[Documentation](../README.md#documentation) · [Review issues](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/issues?q=is%3Aissue+label%3Aupstream) · [Run the monitor](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/actions/workflows/upstream.yml)

The [monitor](../.github/workflows/upstream.yml) checks [SirPlease's Rework](https://github.com/SirPlease/L4D2-Competitive-Rework) every Monday at 12:17 UTC. You can also run **Monitor SirPlease updates** manually on `main`. Changes to the configuration, workflow or monitor script on `main` trigger an immediate check. GitHub may delay scheduled jobs.

The monitor reads [upstream.json](../upstream.json) from `main`. The `reviewed_commit` field records the last upstream commit the team evaluated, including changes it deliberately skipped. Keep the original import revision in the project README and each component's source attribution intact.

## Notifications

Enable **Watch → Custom → Issues** on the Refined repository to receive new issue notifications. Subscribe to the open review to follow additional comments. Notification delivery follows your GitHub settings.

- A new range opens one issue labeled `upstream`. It links the exact comparison, groups files by review priority and includes a checklist.
- A new upstream commit updates the open issue and adds a comment linking the changes since the previous alert. The same range produces no further notifications.
- Keep your checklist and notes below the generated report. The monitor preserves that section. Keep the label and hidden markers intact.
- A partial review updates the remaining range without another comment. When `reviewed_commit` matches the upstream branch tip, the monitor closes the issue. Closing an issue manually silences that range until it changes. It does not advance the review baseline.

The [script](../scripts/ci/upstream.py) uses GitHub's API and the workflow token with read access to contents and write access to issues. It never checks out or executes upstream code, changes repository files, merges commits or publishes releases. Only issues created by `github-actions[bot]` with the monitor marker and label qualify for updates.

## Review process

1. Open the comparison in the issue. The report shows up to ten files per category. GitHub may return only the first 300 files. If the report warns about truncation or divergent history, inspect the complete range in a separate Rework checkout before changing the baseline.
2. Check local changes, dependencies and both operating systems. For an updated SMX, DLL or SO, identify its matching source. Check shared APIs and gamedata against their consumers. Review unclassified files manually.
3. For competitive profiles, follow the [game mode fidelity rules](rules.md#game-mode-fidelity) and distinguish original mode updates from Refined integration work in the [family changelog](metadata.md#recording-updates). Apply selected changes on `develop` following the [component version and changelog rules](rules.md#plugin-and-extension-versions). Record decisions about skipped changes in the issue. Follow the [build and verification steps](development.md#verification).
4. Set `reviewed_commit` to the full upstream SHA through which all changes have been reviewed. Use the exact commit in the comparison, even if newer commits have since arrived. Promote the change to `main` to update or close the issue.

## Preview and tests

With Python 3 and an authenticated GitHub CLI, run these commands from the repository root.

```sh
python3 -m scripts.ci.upstream
python3 -m unittest discover -s tests -p 'test_upstream.py'
```

The preview only reads the upstream API. The tests simulate the issue lifecycle offline. A failed API request fails the workflow and leaves the reviewed SHA unchanged. Check the failed run before retrying.
