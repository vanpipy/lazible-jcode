# The configuration file: what was wrong, what changed, what was checked

Round R-35, 2026-12-16. The requirement of record is
`.swarm/requirements/config-truth-and-completeness.md`. This report is the
gap table for the configuration and for the prompt surfaces that describe it.

Every row names the evidence that settles it: a jcode v1.8.0 `file:line` or
the output of a command this repository runs. A row whose evidence could not
be produced is marked **NOT COVERED**, with the reason.

## What the checklist asked for

The R-34 audit (`reports/jcode-poke-alignment.md`) checked the config
against the v1.8.0 schema (C2) and listed the surfaces the shipped prompts
never mention (C7). This round took the config as its subject and asked one
question of every line of it: **does this line tell the truth about
jcode v1.8.0, and does it give the reader what the file is for?**

The answer was no on three counts, and "no" on a fourth in the sense that
the file was silent where the repository's own docs and prompt tiers make
promises.

## The gaps

| # | gap | evidence | fix |
| --- | --- | --- | --- |
| G1 | The header inverted the direction of the copy: "This file IS the config that runs. It is a verbatim snapshot of the live `~/.jcode/config.toml`". The repository file is the source; the installer copies it out. It also named `~/.jcode` only, although jcode resolves the home as `JCODE_HOME` verbatim, else `home/.jcode` (`crates/jcode-storage/src/lib.rs`, `jcode_dir()`). | `crates/jcode-storage/src/lib.rs` `jcode_dir()`; `scripts/install` writes to the jcode home the installer resolves | The header now states the source → jcode-home direction, names both forms of the home, and teaches the named-provider shape. |
| G2 | The `[hooks]` comment named two hooks ("pre_tool / post_tool") and claimed "no tool call is appended to `~/.jcode/audit.log`". **jcode v1.8.0 has no `audit.log`** — the path has no hit in the whole crate tree — and the pointer to "docs/HOOKS.md" named a file this repository does not ship. | `crates/jcode-config-types/src/lib.rs:869-914` (eight hook commands, three timeout keys, seven env overrides); `crates/jcode-base/src/hooks.rs:1-26` (the dispatch styles); `D:\project\jcode\docs\HOOKS.md` ("All eight command keys … accept either a command string or an array of strings") | The block now names all eight commands, their dispatch styles (observers detached and fire-and-forget; `pre_tool` the gate; `post_tool_feedback` appending to the tool result), the shell-style parsing, `JCODE_HOOKS_DISABLED=1`, the seven `JCODE_HOOK_*` overrides, and the timeouts. The `audit.log` claim and the dangling pointer are gone. |
| G3 | `[display.colors]` was a bare empty table. jcode's own source says an empty map must not be written, because "a bare `[display.colors]` header invites a second one to be appended by hand, and TOML rejects the duplicate, which makes the whole file unreadable". A user who appended their own palette would have made the whole config unreadable. | `crates/jcode-config-types/src/display.rs:113-115` (the `colors` map is `skip_serializing_if` empty) | The table is removed. `[providers]` goes with it, for the same reason: a provider is a named table the user writes, not an empty one the file carries. |
| G4 | The file pinned a key whose value was **not** jcode's default: `agents.swarm_max_concurrent_agents = 32` is the default, so the line was honest, but `agents.swarm_root_effort` and `agents.swarm_effort` were absent, so a reader could not tell what the tiers mean by "unset effort is `low`". | `crates/jcode-config-types/src/lib.rs:601-612`, `crates/jcode-app-core/src/server/spawn_policy.rs:15-20` | `agents.swarm_root_effort = "low"` is pinned, with the reason. `agents.swarm_effort` stays unset (it is an `Option<String>`, and unset resolves to `low`), and the tiers say so. |
| G5 | The prompt tiers and this repository's docs name keys the file never set: `features.todo_gate_digest`, `tools.mcp_tools`, `tools.codemode`, `agents.swarm_model_selection`, `agents.swarm_stall_after_secs`, `agents.swarm_stall_nudge`, `keybindings.auto_poke_toggle`. A reader could not tell whether the file had overridden them or simply not mentioned them. | `crates/jcode-base/src/config.rs:729-747`, `:770-823`; `crates/jcode-config-types/src/lib.rs:1131-1137`, `:601-612`, `:670-680`, `:989-990` | Fifteen keys are now pinned, each with a comment that says why. See the table below. |
| G6 | The README's "Not managed here" section claimed the config "records the removal in a comment" about the hook script, and named `~/.jcode/audit.log` as the trail it left. The trail was the removed script's own output, and jcode v1.8.0 has no such path of its own. | `scripts/uninstall` (the script that wrote the trail); `crates/jcode-storage/src/lib.rs` (no `audit.log` in the jcode home) | The paragraph now says the config carries jcode's own hook surface with every hook left unset, and describes the trail as the removed script's own output. |

## The pinned keys

| key | value | why |
| --- | --- | --- |
| `features.todo_gate_digest` | `false` | the gate continuations stay off, so the incomplete-todo pump is the only host continuation in play |
| `features.todo_gate_diagnostics` | `false` | it only displays which disabled gates would have fired |
| `tools.browser_handoff` | `false` | the browser tools stay direct |
| `tools.auto_background_timeout_ms` | `3000` | a tool call that runs longer hands off to `bg` |
| `tools.mcp_tools` | `"auto"` | the MCP exposure mode the tiers name |
| `tools.mcp_tools_token_threshold` | `8000` | ignored by v1.8.0, pinned so the file matches jcode's own default file |
| `tools.codemode` | `true` | the sandbox tool the tiers name |
| `keybindings.auto_poke_toggle` | `"ctrl+p"` | the pump's switch, next to `/poke off` |
| `agents.swarm_model_selection` | `false` | a spawn's `model` is off by default |
| `agents.swarm_model_allowlist` | `[]` | no model may be named per call |
| `agents.swarm_root_effort` | `"low"` | jcode's own default file writes it, and unset resolves to the same |
| `agents.swarm_stall_after_secs` | `600` | the stall guard the tiers name |
| `agents.swarm_stall_nudge` | `false` | the nudge stays off |
| `server.wake_mode` | `"internal"` | the daemon runs the wake for ambient, await and stall |
| `selfdev.maintainer` | `false` | the maintainer workflow stays off |

`[terminal]` and `[hooks]` are now header-plus-commented-examples blocks, the
shape jcode's own default file uses
(`crates/jcode-base/src/config/default_file.rs:711-751`, `:774-800`): the
keys are there to be read, not to be set. Every other `Option` field stays
unset — an unset `Option` is `None`, while `""` is `Some("")`, so an empty
string is not a way of saying "unset".

## The C7 surfaces, now named in the prompt tiers

The R-34 gap table listed the surfaces the shipped prompts never mention.
Two of them now have a home in the tiers, one per file:

- **the deferral rule** — `config/prompt-overlay.md` §2.2.2: "A tool that
  arrives deferred still counts when it is called: on a provider with native
  deferred loading, `memory`, `schedule` and the other rarely used tools are
  deferred, `load_tools` names the ones the turn needs, and a tool the
  registry does not list is deferred rather than absent."
  (`crates/jcode-app-core/src/tool/load_tools.rs:16`, `:43-50`, `:51-80`,
  `:103-106`.)
- **the same rule from the worker's side** —
  `config/skills/swarm-engineering/SKILL.md` §10 ends the "What a worker
  actually gets." paragraph with it and points at the overlay's
  `#### 2.2.2 Tool-Call Budgets`.

The README gained the rest of the list, in the divergence section that
already describes the tool registry: `codemode` (sandboxed JavaScript to
chain, filter or parallelize tool calls; registered only when the runtime is
available and `tools.codemode` is on —
`crates/jcode-app-core/src/tool/codemode.rs:29-32`, `:76`;
`crates/jcode-app-core/src/tool/mod.rs:611-615`), the MCP exposure modes and
why `auto` protects the provider's prompt cache
(`crates/jcode-base/src/config.rs:729-747`, `:795-802`), and the three
commands the user types rather than the agent: `/loop`, `/overnight`
(`crates/jcode-tui/src/tui/app/state_ui_input_helpers.rs:158-159`) and
`/colors` (`crates/jcode-config-types/src/display.rs:110-111`).

## The checks that ran

All under Git Bash (`C:\Program Files\Git\bin\bash.exe`); the Python
helpers run on `C:\Python312\python.exe`.

| check | result |
| --- | --- |
| `bash -n scripts/{install,common.sh,uninstall}` | exit 0, no output |
| `.swarm/r34-contract.sh` (the 126-row protected-string contract from `39ce723`) | `rows: 126`, `failing now: 0`, `of which already failing at HEAD: 0` |
| `.swarm/r34-c2-check.py` (every shipped key against the v1.8.0 schema) | exit 0, `NO UNKNOWN KEYS`, 23 sections resolve |
| `.swarm/r34-install-test.sh` (install into a throwaway `JCODE_HOME`, then `scripts/install --check`) | `verify: 7 passed, 0 failed, 0 warnings`; the installed config parses with `tomllib` (23 sections, `features.auto_poke: True`) |
| `.swarm/r35-agreement-check.py` (every key the tiers name) | exit 0, `NO DISAGREEMENT: 12 tier-named key(s) agree with the v1.8.0 schema and the shipped config` |
| sizes and headings | `swarm-prompt.md` 6,049 · `prompt-overlay.md` 28,544 (49 headings) · `SKILL.md` 31,685 (79 headings) · all LF, CR=0 |
| the §10 pointer paragraph | 996 bytes (825 at HEAD, same rule) |

The two figures the README records — the tier table and the pointer
paragraph — were measured after the last edit, and the README was corrected
where it did not match (996, not 995).

## What this round does not cover

- **NOT COVERED — the hook script's own behaviour.** The config documents
  the eight hook commands; this repository ships none of them and
  `scripts/uninstall` removes the old installer script. A user who writes
  their own hook is outside the repository's scope.
- **NOT COVERED — the craft skills.** The nine `config/skills/swarm-craft-*`
  files were not touched; the round's subject was the configuration and the
  surfaces that describe it.
- **NOT COVERED — the jcode source itself.** Every statement about
  v1.8.0 was read from `D:\project\jcode` at the current checkout; a later
  jcode release may change the defaults this file pins.
