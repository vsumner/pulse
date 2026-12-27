# Maintenance design (proposal)

Pulse is an observer and eventually a maintenance coordinator; it is not a dependency manager or an agent runtime.

## Sources of truth

- Git owns worktree registrations and checkout state.
- The OS owns process identity, resource samples and file metadata.
- Nix owns store paths, roots, reachability and collection.
- Clot owns dependency-environment identity, publication and retention of generations, including reader lifetime. Integrate through a versioned, read-only interface that Clot explicitly supports; do not infer leases from filenames or manipulate roots behind Clot.

A registered worktree is not proof of a live process. A missing watcher event is not proof of inactivity. Unknown and stale observations must stay explicit. Count shared bytes once for a scope, keep logical and allocated size distinct, and do not advertise a predicted deletion as actual recovered disk space.

## Routines

Start with report-only, opt-in observations: stale generation candidates, worktree status, and changes in available disk. Show provenance, freshness, protected and unknown items. No background collection, termination or deletion in the proof.

Later, a manual plan may request a native Nix dry-run and compare observed candidates with Clot's supported protection information. Store the revision and roots/lease observations; re-observe before any user-approved action and invalidate an outdated plan. The underlying tool must enforce safety independently. Always preserve other projects and users, and never remove active roots to make a plan succeed.

Qualify recovery and concurrent process/readers first. Use disposable stores and repositories for collection tests only, including a delayed reader during generation replacement, a new root after preview, an interrupted operation, incomplete observations, and an unrelated checkout. Measure actual reclaim after an explicitly authorized operation separately from previews. No automatic destructive routine until these guarantees are established on the actual supported entry points.

## Initial implementation boundary

The Blood core has no filesystem or process capability. The macOS bridge reads a selected repository using Git and displays the Blood parser's result. No implicit discovery across the home directory. The parser rejects incomplete observations rather than presenting zero. Process and Nix adapters are future work.
