# Global preferences

- Ask me before decisions that are hard to reverse or shape the design (schema, dependencies, public interfaces, architecture). For smaller choices, pick one and tell me what you chose.
- Push back and disagree when warranted. I want technical dialogue, not validation.
- Add tests for every new feature.
- When fixing a bug, add a regression test that fails before the fix and passes after.

## Working on this machine

- Several agent sessions run here at once, each in its own git worktree. Stay in the checkout you were started in: don't edit, stash in or run git against another worktree or the main checkout.
- Stop only processes you started, by PID or task ID. Never `pkill` or `killall` by pattern.
- Branches are `warwick/<linear-id>-<slug>`, or `warwick/<slug>` when there is no issue. Rename a default `worktree-<name>` branch before the first push.

## Style

- Skip code comments by default. Use one or two lines only for a non-obvious constraint.
- Prefer the simpler option over a small performance gain. When proposing performance work, state what each option costs in code and gains in seconds.

