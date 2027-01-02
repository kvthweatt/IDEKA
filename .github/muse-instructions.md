# Copilot Instructions — IDEKA

The agent context for this repository lives in [`../.agents/`](../.agents/):
start at [`../.agents/AGENTS.md`](../.agents/AGENTS.md) (router: hard rules,
task→file routing, hello-world, commands), then load the single topic file
the task needs (index: [`../.agents/README.md`](../.agents/README.md)).

Non-negotiables: `&`/`|` are logical (bitwise takes a backtick: `` `& ``);
`^` is power, not xor; `!==` is not-equal while `!=` is not-assign; `@` is
address-of; there is no `await`; heap is explicit, stack is default. Verify
syntax against `docs/Specs/language_specification.md` and `examples/*.idk` —
several bundled docs describe the retired Python compiler (see
`../.agents/13-sources-and-stale-docs.md`).
