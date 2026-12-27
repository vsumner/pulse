# Pulse

A local-first, Blood-native resource monitor for developers with many agent worktrees. Inspired by [Corral](https://github.com/noah-pham/corral), with a focus on Nix-backed development environments and safe maintenance.

**Status: experimental proof of concept.** The initial version counts registered worktrees for one explicitly selected repository and presents that snapshot in a macOS status item. It does not monitor processes, calculate reclaimable bytes, hibernate agents, delete worktrees, or run garbage collection.

## Try the initial proof

Requires Apple silicon macOS, Xcode Command Line Tools, Git, and Blood 0.0.23 on PATH (or set `BLOOD=/path/to/blood`).

```sh
./build.sh
./check.sh
./build/Pulse --check /path/to/repo
./build/Pulse /path/to/repo
```

The last command starts the status-item process; choose Quit Pulse to exit. The build also produces an ad-hoc-signed local app bundle: `open -n build/Pulse.app --args /path/to/repo`. The CLI and status item use the same Blood parser. No background monitoring or network requests are made. Counts include all registered worktree records (including bare or prunable registrations, if present), not just active agents.

## Direction

- Observe process CPU, physical memory footprint, disk usage and Git state by explicit repository scope.
- Distinguish estimated logical bytes from verified reclaimable storage, including shared Nix closures.
- Surface read-only maintenance recommendations and explain why a resource is protected.
- Integrate with Clot via a small, versioned observation interface, not private state internals.
- Add manual, previewable maintenance only after disposable tests demonstrate retention, recovery and safe behavior during races.

See [maintenance design](docs/maintenance.md).

MIT licensed. No telemetry.
