# lazible-jcode

My [jcode](https://github.com/1jehuang/jcode) configuration.

This repository is **configuration only**. It holds the values that make jcode
run the way I want, plus ten skills. It does not build, patch or install the
jcode binary.

It is written against **jcode v1.8.0**. Every claim this README makes about
jcode's behaviour carries a `file:line` in the jcode v1.8.0 tree or a
changelog entry; every claim only measured on v0.99.1 is labelled historical
where it survives.

```text
config/config.toml     ->  ~/.jcode/config.toml            verbatim copy
config/skills/*/       ->  ~/.jcode/skills/*/              authoritative
scripts/install        ->  wires the two above
```

Those targets follow the jcode home: `~/.jcode` by default, and
`<jcode home>` when `JCODE_HOME` is set, which is the rule jcode itself
resolves its home by (`crates/jcode-storage/src/lib.rs:164-171`).

## Layout

| Path | What it is |
| --- | --- |
| `config/config.toml` | The live jcode config, verbatim. Edit this. |
| `config/prompt-overlay.md` | Copy of `~/.jcode/prompt-overlay.md`, for review |
| `config/swarm-prompt.md` | Copy of `~/.jcode/swarm-prompt.md`, for review |
| `config/mcp.example.json` | MCP server shape, with placeholder values |
| `config/skills/swarm-engineering/` | The swarm coordination skill |
| `config/skills/swarm-craft-*/` | The nine craft skills: one per role, one per language |
| `scripts/install` | Copies config and skills into `~/.jcode` |
| `scripts/uninstall` | Reverses install |
| `scripts/common.sh` | Shared paths and helpers, sourced by both scripts |
| `docs/native-capability-map.md` | What each `dsh-swarm-workflow` capability becomes in jcode, and what is dropped |
| `.gitignore` | Keeps the live secrets out of git |

`scripts/` holds the two installers and the helpers they share, and nothing
else. There is no test suite in this repository: the checks it used to carry
against itself are in the file history at commit `39ce723`, and the
[Verification](#verification) section says what that costs and what to read
by hand instead.

`config/mcp.json` is the real MCP server list, with the servers you actually
run. It is **not tracked**: `.gitignore` excludes it, because a live MCP
config can carry a bearer token. Nothing in this repo deploys it either. Copy
it to `~/.jcode/mcp.json` yourself if you want those servers live;
`config/mcp.example.json` is the tracked, placeholder-shaped version of the
same file. That `~/.jcode/mcp.json` location is confirmed against v1.8.0:
jcode loads its own global MCP config from `<jcode home>/mcp.json`
(`crates/jcode-base/src/mcp/protocol.rs:723-731`).

## The configuration file

`config/config.toml` is the live jcode config, and this repository keeps it
as the source: `scripts/install` copies it to the jcode home (`JCODE_HOME`
when that is set, `~/.jcode` otherwise), so the file in the repository is the
file that runs. Every key in it exists in the jcode v1.8.0 schema, and the
round that wrote it checked that against the jcode tree: NO UNKNOWN
KEYS (see
[Verification](#verification)).

The rule the file follows: **pin what this repository's docs and prompts
talk about, plus what a reader of the file must know exists; leave the rest
unset.** An unset `Option` field is `None`, while `""` is `Some("")`, so an
empty string is not a way of saying "unset". jcode's own default file
(`crates/jcode-base/src/config/default_file.rs`) is the model: every key
written there carries the reason it is written.

The keys the config round added:

| key | value | why it is pinned |
| --- | --- | --- |
| `features.todo_gate_digest` | `false` | the gate continuations stay off, so the incomplete-todo pump is the only host continuation in play |
| `features.todo_gate_diagnostics` | `false` | it only displays which disabled gates would have fired |
| `tools.browser_handoff` | `false` | the browser tools stay direct |
| `tools.auto_background_timeout_ms` | `3000` | a tool call that runs longer hands off to `bg` |
| `tools.mcp_tools` | `"auto"` | the MCP exposure mode the tiers name |
| `tools.mcp_tools_token_threshold` | `8000` | ignored by v1.8.0, pinned so the file matches jcode's own |
| `tools.codemode` | `true` | the sandbox tool the tiers name |
| `keybindings.auto_poke_toggle` | `"ctrl+p"` | the pump's switch, next to `/poke off` |
| `agents.swarm_model_selection` | `false` | a spawn's `model` is off by default |
| `agents.swarm_model_allowlist` | `[]` | no model may be named per call |
| `agents.swarm_root_effort` | `"low"` | jcode's own default file writes it, and unset means the same |
| `agents.swarm_stall_after_secs` | `600` | the stall guard the tiers name |
| `agents.swarm_stall_nudge` | `false` | the nudge stays off |
| `server.wake_mode` | `"internal"` | the daemon runs the wake for ambient, await and stall |
| `selfdev.maintainer` | `false` | the maintainer workflow stays off |

A second pass at the file asked a harder question than the schema: **does
each pinned key do what its comment says it does?** A key that parses is not
a key that works, and a key the running mode never reads is a lie in this
file's own style. So the rule gained a clause — a pinned key must do what its
comment says, and a key the running mode never reads is not pinned — and
seven of the pins failed it. What the behaviour round changed:

- **`[compaction]`** — `mode = "reactive"` reads exactly two keys,
  `reactive_threshold` and `reactive_threshold_tokens`
  (`crates/jcode-base/src/compaction.rs:947-971`); the proactive and the
  semantic mode own the rest of the section (`:589-630`, `:636-722`). The
  block pinned nine keys the reactive mode never reads, and neither of the
  two it does. The nine are gone — four of them carrying the f32 rendering
  noise of a paste (`ewma_alpha = 0.30000001192092896`) — and the two it does
  are pinned at jcode's own values
  (`crates/jcode-base/src/config/default_file.rs:504-518`). The percentage
  threshold is the arm that fires under the provider pinned here: the
  minimax window is 204,800 tokens
  (`crates/jcode-provider-core/src/models.rs:432-433`), and the token
  threshold sits above it.
- **`[launch_hotkeys]`** — a non-empty `entries` list replaces jcode's
  built-in chords (`crates/jcode-setup-hints/src/launch_hotkeys.rs:165-210`);
  the built-in list is Cmd+; → `$HOME`, Cmd+' → `$LAST_DIR` and Cmd+Shift+' →
  `$LAST_REPO` (`:138-158`), and Windows adds Win+Shift+F23 → `$HOME`
  (`crates/jcode-setup-hints/src/windows_setup.rs:117-126`). The two pinned
  entries dropped the last two chords and the Windows one, and the first
  entry named a directory that does not exist on this host — `resolve_target_dir`
  (`:212-230`) falls back to `$HOME` for a target that is missing, so the
  chord opened the home directory under the repository's name. The entries
  are gone and the built-in chords stand.
- **`safety.ntfy_topic`** — it is an `Option<String>`
  (`crates/jcode-config-types/src/lib.rs:1391`), so `""` was `Some("")`, not
  unset, and jcode would have posted to `https://ntfy.sh/` with no topic
  (`crates/jcode-app-core/src/notifications.rs:214-216`). It is unset now, and
  the topic comes from `JCODE_NTFY_TOPIC` at runtime
  (`crates/jcode-base/src/config/env_overrides.rs:715-716`).
- **`ambient.allow_api_keys`** — v1.8.0 parses it and nothing reads it: the
  ambient runner has no key or OAuth branch, and the crate tree mentions the
  field only in the field, the default and the default file. It is commented
  out with that reason.
- **`notifications.turn_complete_sound`** — "Ignored on non-macOS platforms"
  (`crates/jcode-config-types/src/lib.rs:1368-1371`), so it does nothing on a
  Windows host. It is commented out with that reason.
- **`tools.profile` and `acp.tool_profile`** — the legacy spellings mean the
  full tool set, as the empty string does
  (`crates/jcode-base/src/config_tests.rs:646-663`); both now read `"full"`,
  the spelling jcode's own file writes
  (`crates/jcode-base/src/config/default_file.rs:475`, `:520-528`).
- **`websearch.prefer_native`** — it replaces the local tool with the
  provider's own server-side search, but only on an Anthropic first-party API
  or an OpenAI Responses route
  (`crates/jcode-provider-anthropic-runtime/src/native_web_search.rs:82`,
  `crates/jcode-provider-openai-runtime/src/native_web_search.rs:66`). It is
  written down now, with the note that the provider pinned here is not one of
  them, so the local engine runs.

The `[provider]` block keeps every key it had and now says what each one
reaches. Two of them reach a request only on an OpenAI route:
`openai_reasoning_effort` and `openai_service_tier`
(`crates/jcode-provider-openai-runtime/src/lib.rs:985-1039`, and the effort
only for the zai profile on the compatible route,
`crates/jcode-provider-openrouter-runtime/src/lib.rs:864-870`) — under the
pinned provider both are parsed and ignored. `default_model` is kept only
when an available route matches it **exactly**
(`crates/jcode-base/src/auth/lifecycle.rs:225-258`); the static minimax
catalog lists `MiniMax-M2.7` down to `MiniMax-M2` and no `MiniMax-M3`
(`crates/jcode-base/src/provider_catalog.rs:608-620`), so the pinned id is the
one that runs only while the live catalog still offers it.

Two tables were **removed**, and the reason is jcode's own: an empty map is
not written, because a bare `[display.colors]` header invites a second one
to be appended by hand, and TOML rejects the duplicate, which makes the
whole file unreadable
(`crates/jcode-config-types/src/display.rs:113-115`). `[display.colors]`
and `[providers]` are gone from the shipped file; the user writes
`[providers.<name>]` for a named provider and `[display.colors]` for the
palette, and the shipped file no longer sits there waiting for the second
header.

`[terminal]` and `[hooks]` are now header-plus-commented-examples blocks,
the shape jcode's own default file uses
(`crates/jcode-base/src/config/default_file.rs:711-751`, `:774-800`): the
keys are there to be read, not to be set. The hooks block names all eight
hook commands of v1.8.0 (`pre_tool_transform`, `turn_start`, `turn_end`,
`session_start`, `session_end`, `pre_tool`, `post_tool`,
`post_tool_feedback`), their dispatch styles and their env overrides, and
sets none of them. See
[Hooks are live, and `pre_tool` can veto](#hooks-are-live-and-pre_tool-can-veto).

## Where this repo diverges from the shared lineage

This repo came out of the same policy lineage as the DSH `swarm-workflow`
plugin: the same four thresholds, the same budgets, the same end event, the
same frozen target set and re-read rule, the same verification phase, and the
same brief contract. That spine lives in `config/prompt-overlay.md` §2.2.1–
§2.2.5, `config/skills/swarm-engineering/SKILL.md` §2.3.1–§2.3.5 and
`config/swarm-prompt.md`; it is shared, it is still correct, and this repo
does not change it.

The runtime is not shared. DSH and jcode are different products with
different surfaces, so a policy sentence that names a DSH surface names
nothing in jcode — the jcode tool registry is
`crates/jcode-app-core/src/tool/mod.rs:450-666`, and it is a different list.
This section is the map of that difference, so a reader can tell which of this
repo's instructions still work. Every claim below carries a `file:line` in
the jcode v1.8.0 tree (git `0cc049e7e`) or a changelog entry. Those paths are
relative to the jcode checkout, not to this repository: `crates/...` and
`docs/...` are jcode's, and this repo's own files are `config/...`, `scripts/...`
and `docs/native-capability-map.md`.

### The prompt layers, and where this repo's files land

jcode v1.8.0 assembles the system prompt from ordered layers joined with
`\n\n`, and **later wins** (`crates/jcode-base/src/prompt.rs:449`):

| # | Layer | Where it comes from |
| --- | --- | --- |
| 1 | Base system prompt | built-in; overridable by `./.jcode/system-prompt.md` then `~/.jcode/system-prompt.md`, first non-empty file wins (`crates/jcode-base/src/prompt.rs:9-20`, `:391`) |
| 2 | Capability modules | the `capabilities` argument (`crates/jcode-base/src/prompt.rs:391`) |
| 3 | Product self-dev guidance | desktop, else CLI/TUI selfdev (`crates/jcode-base/src/prompt.rs:397-405`) |
| 4 | `AGENTS.md` | project `./AGENTS.md`, then global `~/AGENTS.md` (`crates/jcode-base/src/prompt.rs:407-411`) |
| 5 | **Prompt overlay** | project `./.jcode/prompt-overlay.md`, global `~/.jcode/prompt-overlay.md` (`crates/jcode-base/src/prompt.rs:418-423`) |
| 6 | Preferred tools | project/global `.jcode/preferred-tools.md` (`crates/jcode-base/src/prompt.rs:425-431`) |
| 7 | Memory + active skill | in-memory memory prompt, `# Active Skill`, skills list; dynamic, not cached (`crates/jcode-base/src/prompt.rs:433-447`, `:571-575`) |

Two consequences for this repo. Layer 5 is `~/.jcode/prompt-overlay.md`,
which is where jcode reads the overlay from, so a copy placed there lands in
the right layer rather than beside it — `scripts/install` does not write that
file, because the live copy is the user's to edit (see
[Install](#install)). And the swarm routing prompt is **not** one of
these layers: it is its own file, `.jcode/swarm-prompt.md`, editable in the
TUI with `/swarm-prompt`, and new agents load it immediately while running
agents keep their captured copy (`docs/SYSTEM_PROMPT_CONFIG.md:51-54`).

Prompt edits take effect for **new sessions only** — a running session keeps
the prompt it captured (`docs/SYSTEM_PROMPT_CONFIG.md:47-48`). `~/.jcode`
respects `JCODE_HOME` (`docs/SYSTEM_PROMPT_CONFIG.md:30`;
`crates/jcode-storage/src/lib.rs:164-169`).

A Skill is a directory holding a file named exactly `SKILL.md`
(`crates/jcode-base/src/skill.rs:492-510`), whose front-matter must carry
`name` and `description` (`crates/jcode-base/src/skill.rs:585-592`,
`:671-672`). The global root `~/.jcode/skills` has the highest precedence of
the three global roots (`crates/jcode-base/src/skill.rs:283`, `:291-296`), so
this repo's ten skills are read from where it installs them.

### The tool registry, and the surfaces that do not exist

The vocabulary a jcode prompt may use is the registry in
`crates/jcode-app-core/src/tool/mod.rs` — `base_tools()` at L450-574,
`new()` at L576-634, `definitions()` at L637-661, `tool_names()` at L663-666.
The names this repo's policy leans on are `todo` (`:520`), `bg` (`:521`),
`schedule` (`:539`), `skill_manage` (`:564`) and `swarm` (`:572`). The
jcode-native surfaces with no DSH equivalent are `session_search` (`:525`),
`jcode_docs` (`:517`), `bg` (`:521`), `schedule` (`:539`),
`skill_manage` (`:564`) and the inline swarm panel
(`crates/jcode-config-types/src/lib.rs:724-729`).

The half that matters for a port from another host is the list of what
**does not exist** in jcode v1.8.0:
- no agent-team board: `team_task_create`, `team_task_get`, `team_task_list`
  and `team_task_update` are not tools, and neither are `swarm_task` or
  `swarm_graph`;
- no `spawn_teammate` and no `interrupt_agent`;
- no `job_output`, `job_list` or `job_kill`, and `schedule` is **one** tool,
  not a create/update/delete trio;
- no `create_goal`, `get_goal` or `update_goal`;
- `todo_write` is not a registered name but an alias of `todo`
  (`crates/jcode-tool-types/src/lib.rs:99`), and `list_agents` and
  `send_message` are `swarm` sub-commands rather than tools;
- `subagent` is deprecated and unregistered (`docs/RUNTIME_COMMANDS.md:59-62`).

So a requirement of record lives in the `todo` tool's lanes: jcode has no
board to put it on — the registry's `base_tools()`
(`crates/jcode-app-core/src/tool/mod.rs:450-574`) has no board entry.

Three tools in the registry are easy to miss, because one of them is not
model-visible at all. `load_tools` is added only when a tool has been
deferred, and its description names the deferred ones
(`crates/jcode-app-core/src/tool/load_tools.rs:16`, `:43-50`, `:51-80`),
which is why a tool missing from the registry is deferred rather than
absent. `codemode` runs sandboxed JavaScript to chain, filter or
parallelize tool calls, MCP tools included, and it is registered only when
the runtime is available and `tools.codemode` is on
(`crates/jcode-app-core/src/tool/codemode.rs:76`,
`crates/jcode-app-core/src/tool/mod.rs:611-615`). The MCP tools themselves
reach the model by `tools.mcp_tools`: `auto` never changes the cached tool
list when a server connects late, so the provider's prompt cache survives
(`crates/jcode-base/src/config.rs:729-747`, `:795-802`).

Three more commands are the user's, not the agent's: `/loop` repeats the
current task on a schedule, `/overnight` runs a supervised overnight
coordinator (`crates/jcode-tui/src/tui/app/state_ui_input_helpers.rs:158-159`),
and `/colors` lists the display roles
(`crates/jcode-config-types/src/display.rs:110-111`). Work that must outlive
the turn is scheduled with `schedule` or handed to `bg`.

### Swarm spawn modes, and what a worker inherits

The spawn modes are `visible`, `headless`, `inline` and `auto`
(`crates/jcode-config-types/src/lib.rs:718-754`); the parser also accepts the
legacy `"headed"` (`:735-743`), `"visible"` is migrated once to `"inline"`
(`crates/jcode-base/src/config/config_file.rs:440-523`), `"background"` is
rejected (`crates/jcode-base/src/config_tests.rs:209-265`), and the default
is `inline` (`crates/jcode-base/src/config/default_file.rs:663`).

`headless` is an in-process worker with no terminal window
(`crates/jcode-config-types/src/lib.rs:721-723`); `inline` is headless plus a
live inline gallery of each worker's streaming output
(`crates/jcode-config-types/src/lib.rs:724-729`;
`crates/jcode-app-core/src/server/headless.rs:101-109`). The
`swarm_panel_focus` keybinding is active only in `inline` mode
(`crates/jcode-base/src/config/default_file.rs:95-99`).

What a worker gets, and what it does not:
- a **fresh tool registry** of its own, not the coordinator's
  (`crates/jcode-app-core/src/server/headless.rs:72`), plus the MCP tools for
  its working directory (`:82-89`);
- the coordinator's **model**, unless `agents.swarm_model` overrides it
  (`crates/jcode-config-types/src/lib.rs:601`;
  `crates/jcode-app-core/src/server/comm_session.rs:395-405`); an override
  keeps the coordinator's provider key and auth route only when the worker
  runs the coordinator's own model — a different model brings its own
  provider
  (`crates/jcode-app-core/src/server/spawn_model_selection.rs:144-175`) — and
  the spawn is refused if the worker would run a different model than the one
  asked for
  (`crates/jcode-app-core/src/server/headless.rs:115-124`, `:152-162`);
- **effort pinned** by `agents.swarm_effort`, not selectable per call
  (`crates/jcode-app-core/src/server/comm_session.rs:342-347`, `:406-409`);
  unset effort is `low`
  (`crates/jcode-app-core/src/server/spawn_policy.rs:15-20`);
- a slot under `agents.swarm_max_concurrent_agents` — default 32, and `0`
  disables that configurable guard rather than removing the limit: the hard
  1,000-member ceiling still stands
  (`crates/jcode-config-types/src/lib.rs:664-665`;
  `crates/jcode-swarm-core/src/lib.rs:50`), enforced per swarm under an
  admission lock
  (`crates/jcode-app-core/src/server/comm_session.rs:707-729`). The error
  names the key: *"Swarm live-agent limit reached (max {limit}, configured by
  agents.swarm_max_concurrent_agents)…"*
  (`crates/jcode-app-core/src/server/comm_session.rs:1175-1185`);
- a stall guard: `agents.swarm_stall_after_secs` (default 600) and
  `agents.swarm_stall_nudge` (off by default)
  (`crates/jcode-config-types/src/lib.rs:672-677`).

The `swarm` tool advertises twelve actions: `spawn`, `message`, `status`,
`plan_status`, `list`, `summary`, `await_members`, `stop`, `resume`, `retry`,
`list_models` and `list_swarms`
(`crates/jcode-app-core/src/tool/communicate.rs:500-513`). The aliased ones
are `message` (aliases `send`, `msg`, `send_message`, `dm`, `dm_session`,
`direct_message`, `whisper`), `list` (aliases `agents`, `members`,
`list_agents`, `list_members`, `roster`), `stop` (aliases `kill`, `terminate`)
and `list_models` (aliases `models`, `model_list`, `list_model`,
`list_providers`, `list_routes`)
(`crates/jcode-app-core/src/tool/communicate.rs:638-649`). A
per-call `spawn_mode` overrides the configured mode
(`crates/jcode-app-core/src/tool/communicate.rs:728-730`).

### Memory is Jev, not embeddings

jcode v1.8.0's recall has **no embedding model, no BM25 candidate prefilter,
no generative reranker, no consensus sidecar and no old-pipeline fallback**
(`docs/MEMORY_ARCHITECTURE.md:5-30`); the `embeddings` Cargo feature is
opt-in, for benchmarks only. The live backends are decision providers —
OpenRouter, TypeSafe, AI/ML API, and the jcode subscription through a
trusted gateway `/v1/decisions` — auto-ordered jcode → TypeSafe → OpenRouter
→ AI/ML API, with no fallback after a failure
(`crates/jcode-base/src/jev/route_resolution.rs:18-43`) and a threshold
finite in `0.8..=1.0`. The architecture note lists OpenRouter before TypeSafe
(`docs/MEMORY_ARCHITECTURE.md:53-55`); the code is the authority.

The keys are `agents.memory_jev_provider` (default `"auto"`),
`agents.memory_jev_threshold` (default `0.8`) and `agents.memory_jev_model`
(`crates/jcode-config-types/src/lib.rs:618-627`). The embedding-and-rerank
pipeline is legacy here: `agents.memory_embedding_backend` (default
`"local"`) is documented as a legacy benchmark backend that Jev recall never
uses (`crates/jcode-config-types/src/lib.rs:645`), and
`memory_rerank_cadence`, `memory_rerank_votes` and
`memory_rerank_min_agree` (`:636`, `:639`, `:642`) are ignored by Jev recall
(`docs/MEMORY_ARCHITECTURE.md:124-131`).
`agents.memory_sidecar_enabled` (default `true`,
`crates/jcode-config-types/src/lib.rs:633`) is the optional
**text-extraction** sidecar, gated at `crates/jcode-base/src/memory.rs:120-126`;
recall does not depend on it.

### Hooks are live, and `pre_tool` can veto

jcode v1.8.0 has eight hook events: `turn_start`, `turn_end`,
`session_start`, `session_end`, `pre_tool`, `post_tool`,
`post_tool_feedback` and `pre_tool_transform` (`docs/HOOKS.md:24-26`, `:59`),
configured as TOML `[hooks]` in `~/.jcode/config.toml`
(`crates/jcode-base/src/config.rs:619`;
`crates/jcode-config-types/src/lib.rs:869`).

`pre_tool` runs synchronously before every tool call and **can block it**:
exit code 2 blocks the call and its stderr (trimmed, 2000-character cap)
becomes the tool error, and exit 0 with
`{"hookSpecificOutput":{"permissionDecision":"deny"|"ask"}}` blocks as well
(`docs/HOOKS.md:156-192`). It fails open on any other exit code, on a timeout
(default 5 s) or on a spawn error (`docs/HOOKS.md:165-167`, `:194-196`).
`pre_tool_transform` runs *before* the gate and can rewrite the tool input
(`docs/HOOKS.md:215-218`), and `JCODE_HOOKS_DISABLED=1` is the recursion
guard (`docs/HOOKS.md:63`). No hook event covers a board, tasks or teams:
the hook surface is turn, session and tool lifecycle only. This repo
configures no hooks, so the veto power is available to it and unused by it.

### The Safety System is a design, not a shipped feature

`docs/SAFETY_SYSTEM.md` has status *Design*, and Implementation Phases 1–5
have every checkbox unchecked (`docs/SAFETY_SYSTEM.md:509-539`). Its model is
two tiers — *auto-allowed* (`:87-100`) and *requires-permission*
(`:102-131`) — with **no always-denied tier** (`:17`), and its only intended
consumer is ambient mode (`:6`). So a policy may not promise that unattended
work is gated by that tier model. What constrains an ambient cycle is the
restricted ambient tool set
(`crates/jcode-app-core/src/ambient/runner.rs:936`) plus the documented
branch and PR rules (`docs/AMBIENT_MODE.md:725-734`).

The ambient channel is ntfy under `[safety]`
(`crates/jcode-config-types/src/lib.rs:1391-1393`;
`crates/jcode-app-core/src/notifications.rs:213-221`); the interactive-TUI
channel is the separate `[notifications]` section
(`crates/jcode-config-types/src/lib.rs:1347-1384`). The ntfy topic is unset
in jcode's own default file
(`crates/jcode-base/src/config/default_file.rs:942-944`) and unset in this
repository's config, because an empty string is `Some("")`, not unset, and
jcode would then post to `https://ntfy.sh/` with no topic
(`crates/jcode-app-core/src/notifications.rs:214-216`). The topic comes from
`JCODE_NTFY_TOPIC` at runtime
(`crates/jcode-base/src/config/env_overrides.rs:715-716`), so ntfy pushes go
nowhere until one is set.

### The review surfaces

The conclusion this repo has carried since v0.99.1 — a historical observation
— still holds in v1.8.0, and it is spelled out in
[Native review surfaces](#native-review-surfaces): the automatic end-of-turn
trigger returns early when `app.is_remote`
(`crates/jcode-tui/src/tui/app/commands_review.rs:937-938`, `:950-951`), so
it never fires in the product TUI. What v1.8.0 added is a background-task
**elapsed-runtime** nudge, not an automatic code review
(`crates/jcode-app-core/src/server/background_tasks.rs:212-221`).

### The pump: jcode continues the turn on its own

This is the one behaviour that makes the same policy text behave differently
here than in the shared lineage, and it is worth stating plainly.

While the session's todo list holds an incomplete todo, jcode ends the turn by
starting the next one itself. The prompt it sends back is the whole message:
"You have N incomplete todo(s). Keep working on them."
(`crates/jcode-todo-policy/src/lib.rs:763-773`, the constant at `:777`), framed
as a system reminder that says it is not from the user (`:784-790`). The
decision is made in the follow-up policy
(`crates/jcode-todo-policy/src/followup.rs:266-358`): the incomplete todos are
split into `actionable` and `blockers` (`:301-330`), and **when anything is
actionable the poke is sent — on every turn** (`:354-358`, `poke_incomplete`
at `:497-515`). The gate that stops the nagging after five attempts
(`MAX_GATE_ATTEMPTS`, `:25`, `:406`) cannot trip in that case, because
`poke_incomplete` resets the counter on the way out (`:508`): "Open todos mean
the model is iterating; gate exhaustion only trips when the gate itself stops
moving."

The TUI path is the local one (`crates/jcode-tui/src/tui/app/input.rs:1487-1525`);
the product TUI is a wire-connected client, so the daemon's loop does it
(`crates/jcode-app-core/src/server/runtime_ssh_loops.rs:680-700`, armed from
`features.auto_poke` at `:687`, with the comment "Actionable todos can continue
indefinitely." at `:688`). The flag is on by default
(`crates/jcode-config-types/src/lib.rs:1134`, `:1164`) and `/poke off` is the
user's switch (`crates/jcode-tui/src/tui/app/commands.rs:82`, handled at
`:1959-1962`, which clears the queued pokes and the default-on re-arm at
`:151-161`).

There are exactly four ways out of it, and the prompt tiers now name all four:

1. Complete the todo — `status: "completed"`, with its evidence.
2. Withdraw it — the `cancel` array with a non-empty reason
   (`crates/jcode-app-core/src/tool/todo.rs:357`, recorded at `:370`, which
   removes the todo from the list at `:499-500`).
3. Make it a blocker — `requires_user_auth`, `waiting_on` a running task,
   `assigned_to` a running worker, or the goal's `cannot_complete`
   (`crates/jcode-app-core/src/tool/todo.rs:1077-1095`, `:1200-1203`; the
   classification at `crates/jcode-todo-policy/src/followup.rs:305-324`).
4. `/poke off`.

Without them the loop is exact, and it is the failure this repo's tiers used to
produce: the policy says a requirement without evidence is `not demonstrated`
and never `met` (`config/skills/swarm-engineering/SKILL.md` section 12), and a
requirement that cannot be evidenced cannot honestly be completed. So it stayed
open, the host re-entered the model after every turn, and the model went back
for the evidence — forever, with the honest verdict never changing. That is
what "always in the evidence-hunt" looked like from the outside. The fix is in
the tiers, not in the model: the core Skill's section 13 now maps every verdict
onto the todo state it leaves behind, and the Skill's section 2.3.4 regains the
two rules that keep a lane writing instead of re-reading.

The shared lineage has no such pump — the same search over the DSH checkout and
over the swarm plugin for `auto_poke`, `Keep working on them` and `incomplete
todo` returns nothing — which is why the identical policy there lengthens the
deliberation without losing the focus.

## The three prompt tiers

The swarm guidance is split across three files because jcode loads them at
different costs, in different places (`crates/jcode-base/src/prompt.rs:449-575`).

| File | Loaded as | Cost | Holds |
| --- | --- | --- | --- |
| `config/swarm-prompt.md` | the `swarm` tool description | always-on, every session | model routing, when to spawn, what a brief must carry |
| `config/prompt-overlay.md` | a system-prompt layer | always-on, every session | the always-on global policy: delegation, verification, acceptance, and the worker-facing rules |
| `config/skills/swarm-engineering/SKILL.md` | a Skill, on demand | only when loaded | the Developer / Tester / Reviewer methods |

Those are jcode v1.8.0 surfaces: the `swarm` tool is in the registry
(`crates/jcode-app-core/src/tool/mod.rs:572`), the overlay is layer 5 of the
prompt stack, read from `./.jcode/prompt-overlay.md` or
`~/.jcode/prompt-overlay.md` (`crates/jcode-base/src/prompt.rs:418-423`),
and a Skill is a directory holding a file named exactly `SKILL.md`
(`crates/jcode-base/src/skill.rs:492-510`). The swarm routing prompt is its
own file, `.jcode/swarm-prompt.md`, editable in the TUI with `/swarm-prompt`;
new agents load it immediately and running agents keep their captured copy
(`docs/SYSTEM_PROMPT_CONFIG.md:51-54`). The Skill is not a prompt layer: it
is activated on demand, and the prompt carries an `# Active Skill` block only
for the activated one (`crates/jcode-base/src/prompt.rs:433-447`).

`swarm-prompt.md` is the expensive one. It becomes a tool description, so it
is sent on every request in every session, including spawned workers. Keep it
to routing and brief requirements, and put policy in the overlay instead.

Measured on v0.99.1 — a historical measurement, not re-measured on v1.8.0 —
with `jcode run --json`, using input tokens per request. Run it from this
repository so the working directory matches the table:

```
jcode run --json "reply with the single word: ok"
```

| swarm prompt | overlay | input tokens per request |
| --- | --- | --- |
| old | old | 18,440 |
| new | old | 16,163 |
| new | new | 17,867 |
| old | new | 20,144 |

Each cell is the reading the provider gave most often, and each is subject to
the spread described below. In a production log, the cell's own request-size
class matched the value above 94%, 90%, 81% and 95% of the time respectively.
Read a cell as "the usual reading", not as an exact constant.

In that measurement, swapping only the swarm prompt saved 2,277 input tokens
per request. That is the isolated saving for the tool description, and it is
the reason the split exists. The overlay grew to absorb the policy that used
to live in the tool description, and it costs 1,704 tokens wherever it is
carried, so the net saving of the combined change against the old baseline is
smaller: the old baseline down to 17,867, a saving of 573 tokens per request.

In bytes the move was larger than the net suggested. The tool description
shrank from 17,082 bytes before the split to 4,084 bytes at the revision this
table was measured (commit `58a2699`, 2026-11-08), and the overlay grew from
12,143 bytes before the split to 20,134 at that same revision. The net gain
is the small part. The rest of the value is structural: the overlay is a
system-prompt layer that can be edited on its own, and the two files have
different reload behaviour, described below.

Those byte counts describe one revision and will drift. The sizes in the table
below are measured again after every change to the tiers. Check them against
the files themselves, `wc -c`, before trusting any figure in this file.

The swarm prompt's size is the one that matters for cost, because it is sent on
every request in every session. It is held under a ceiling, and the ceiling is
a number to check by hand rather than a judgement to leave to review.

All three tiers are held under a ceiling now, at the size each one can carry
without losing policy:

| Tier | Ceiling | Size now | Headroom | Why its bytes cost |
| --- | --- | --- | --- | --- |
| `config/swarm-prompt.md` | 7,000 | 6,049 | 951 | sent on every request in every session |
| `config/prompt-overlay.md` | 34,500 | 28,544 | 5,956 | loaded once per session |
| `config/skills/swarm-engineering/SKILL.md` | 37,500 | 31,685 | 5,815 | loaded only when the Skill is activated |

The swarm prompt's ceiling is the strict one, because it is the only tier whose
bytes are paid on every request, and the two always-on tiers sit close to
theirs. `wc -c` against the files themselves is the check now. Nothing fails
when a tier grows past its number; the number is here so that the growth is
visible.

A ceiling is a measured target, not a guess. The three ceilings were
re-measured at revision `349d065`, where the files weighed 5,999, 33,490 and
37,091 bytes, and each ceiling is that size rounded up to the next 500 bytes:
6,000, 33,500 and 37,500. The ceilings do not move with the files; the sizes
in the table do. A ceiling derived from the current size would be a change
detector rather than a budget: it could tell you that a file grew, but not
that it is too large for its purpose.

The three ceilings were re-measured a second time, for the jcode v1.8.0
retarget, where the files weighed 6,891, 34,174 and 37,385 bytes, and the
ceilings are those sizes rounded up to the next 500 bytes: 7,000, 34,500 and
37,500. Two of the three moved and one did not. The swarm prompt's and the
overlay's now carry facts the old tiers did not have — the real swarm
sub-commands, what a worker inherits, the review surfaces jcode v1.8.0
actually has, the concurrency and stall keys — and the core Skill's did not
move, because the compression pass gave back the bytes the new facts needed.
The rise is reported here rather than trimmed out of the tiers: a rule
removed to hold a number down is a rule the reader can no longer check.

The three ceilings were re-measured a third time, for the convergence round,
where the files weighed 6,983, 34,431 and 37,422 bytes, and the ceilings are
those sizes rounded up to the next 500 bytes: 7,000, 34,500 and 37,500. None
of them moved, and that is the point of the round: it added rules rather than
facts. The pump and the four ways out of it, the verdict-to-todo-state
mapping, the failed-read and write-first rules, and the convergence layer the
port had dropped all went in. The bytes they cost came out of restatement
instead of rules — 512 bytes compressed in the swarm prompt, 542 in the
overlay, 960 in the Skill — so the ceilings held while the policy grew.

The three ceilings were not re-measured a fourth time, for the compression
round, and that is the point of that round too: it took restatement out of the
tiers without moving a rule. The files weighed 6,049, 28,258 and 31,514
bytes, and the headroom under the same 7,000, 34,500 and 37,500 ceilings is
951, 6,242 and 5,986 bytes. The ceiling is a budget and not a ratchet: it
says what a tier may carry, and a round that gives bytes back does not lower
what the tier is allowed to carry later. A ceiling re-derived from the
smaller files would be the change detector this file warns against - it could
tell you that a file grew, but not that it is too large for its purpose - so
the budget stays where it was and the table carries the new sizes.

The tiers grew a little in the config round, and what they carry is a rule
rather than restatement: the deferral rule (a rarely used tool is deferred,
not absent, and `load_tools` is how a turn names it) now sits in the
overlay's budget section and in the Skill's section 10. The files weigh
6,049, 28,544 and 31,685 bytes, and the headroom under the same 7,000,
34,500 and 37,500 ceilings is 951, 5,956 and 5,815 bytes.

The structure of the tiers was asserted the same way, by a suite that is no
longer in the tree. What it checked is worth keeping in the reader's head:
the heading hierarchy of the overlay and the Skill is well formed, every
numbered heading sits at the depth its number implies, and the section
references between the files resolve to headings that exist. A renamed
heading is now a broken reference rather than a failed check, so the
cross-references in this README and in the three prompt files are the ones to
read after a rename.

### What the compression pass cut

The three tiers were rewritten to fit their ceilings, and the rewrite was
measured rather than asserted. A rule-preservation tool compared every rule of
the revision the pass started from against the rewrite and reported none gone
on any of the three files, and a protected-content contract held 126 exact
strings and heading references across the tiers. Both are in the file history
at commit `39ce723`; neither is in the tree now. The rule tool cannot be
rerun against the current tree — it needs the tree it was written for — but
the contract can: `git show 39ce723:scripts/prompt-contract.json` returns the
126 rows, and each row is a string or a heading that must still be present in
the tier it names. The current tree passes all 126, so the paragraph below
records a check you can repeat.

What the pass removed was prose that repeated a rule stated beside it:
explanations of a threshold that the threshold already makes plain, examples
that carried no claim of their own, the reasoning behind rules the rules
already give, and the version-specific detail in the review-surface
description. The rules themselves stayed: the four thresholds that end an
investigation, the read-phase budget, the rule that the end event binds the
next action, the rule that the second read of a path needs a reason, the rule
that the verification phase ends at the first of four conditions, and the rule
that the report is the last call.

A rewrite can lose a rule without losing a word, and it was the rule check
that found it. A rule was recognised by its deontic marker, so a sentence that kept every
content word but dropped its "must" stopped being a rule and stopped being
checked. Every such sentence was restored with its marker, and the restored
wording is what the files carry now.

### The provider's input count varies for the same request shape

The measurement below is a **v0.99.1-era** one — a historical record of a
production log window ending 2026-11-08, not a description of the current
product. The `file:line` references in the measurement are historical v0.99.1
lines, and this repo has not re-verified them against the v1.8.0 tree.

The table above is stable, but the provider's own input count is not always
reproducible, and the cause is not in these files. On MiniMax-M3 through
`/v1/chat/completions`, requests that carried the same provider-visible
shape were sometimes reported 108 tokens apart.

`input=` in the log is the provider's own number, not a jcode estimate. On
v0.99.1 — a historical note, not re-verified against v1.8.0 — the provider's
`usage.prompt_tokens` was read in
`crates/jcode-provider-openrouter/src/stream.rs:481`, carried as
`StreamEvent::TokenUsage { input_tokens }`, and written to the log unchanged at
`crates/jcode-app-core/src/agent/turn_loops.rs:845`. jcode's own tokenizer
estimate is a separate field, `Prompt prefix estimate: total=`.

What was measured, on a production log window ending 2026-11-08 23:30, with
694 request fingerprints paired to their completion by session:

- Every `request_hash` was unique, and each one mapped to exactly one
  reported input count. No request hash produced two counts. The hash is the
  first 8 bytes of a SHA-256 of the serialized request
  (`crates/jcode-provider-core/src/fingerprint.rs:43`), so it identifies a
  request but is not by itself proof that two requests had identical bytes.
- Grouping requests by provider-visible shape (`request_json_chars`,
  `item_count`, `system_hash`, `tools_hash`, `tool_count`) produced 105 groups,
  24 of which received two or more different counts. In all 24 the only
  fingerprint fields that differed were `request_hash`, `input_hash`,
  `item_hashes_hash` and `last_item_hash`.
- The common difference was 108 tokens: 16 of the 24 groups split by exactly
  108, four by 109, one by 107, and three by 1. The largest spread anywhere in
  the window was 109 tokens.

Those three bullets are reproducible from the production log alone, and the
analysis script is kept outside this repo because it reads the machine's log
directory. It is a read-only script, and the pairing rule it applies is
described below. Running it against the same log window reproduces the
figures: 694 paired rows, 105 shape groups, 24 split groups, and the delta
histogram `{1: 3, 107: 1, 108: 16, 109: 4}`. What is *not* reproducible is
anything that relied on the captured wire bodies, because that capture set was
deleted. The section below says which is which.

The pairing rule matters here, so it is stated rather than assumed. The log
truncates the session name to 20 characters
(`crates/jcode-logging/src/lib.rs:184`), so one log prefix can cover several
distinct sessions: 232 prefixes covered 652 real sessions in this window, and
110 of those prefixes covered more than one. A completion therefore has to be
paired against the right session, and a request that failed never logs a
completion at all. Pairing each completion with the *oldest* outstanding
fingerprint in its prefix mispairs 16 of the 694 rows and adds five spurious
split groups, with spreads up to 2,386 tokens; pairing it with the *most recent*
outstanding fingerprint leaves two fingerprints unpaired instead, which is what
a failed request looks like. Three independent pairings agree on the numbers
above: full session id from the turn-cancel records, full session id from the
session file timestamps, and most-recent-first within the truncated prefix.

Note what the prefix estimate does and does not show. `Prompt prefix estimate:
total=` is computed from the system prompt and the tool list alone
(`crates/jcode-app-core/src/agent/prompting.rs:81`), and does not count message
content. Its being constant across a split group is therefore a property of how
it is computed, not an independent finding that the two requests were the same
size. The independent evidence that the requests were the same size is
`request_json_chars`: every member of a split group has an identical request
byte count.

The strongest evidence is in the cache accounting. In the 74,177-byte class,
the provider reported `cache_read` values of 17,801 and 17,803 alongside the
higher `input=17975`, against 17,664 and 17,695 alongside `input=17867`. Pair
the two counts that share an uncached remainder and the whole difference lands
in the cached part:

| `input` | `cache_read` | uncached remainder | rows |
| --- | --- | --- | --- |
| 17,867 | 17,695 | 172 | 4 |
| 17,975 | 17,803 | 172 | 11 |

Same remainder, so the uncached tail did not move. The provider counted 108
more tokens and also served 108 more tokens from its cache. The same pattern
holds in the 74,032-byte class, where `17827`/`17695` and `17935`/`17803`
share a remainder of 132.

A replay experiment was run against this, and it does not support the claim
that was originally made for it here, so that claim has been removed rather
than softened. The capture set it read from has been deleted, and the analysis
script that quoted it now prints the figures as a literal string when the
capture directory is missing instead of recomputing them, so the figures cannot
be reproduced. They are also not consistent with the log: the 74,177-byte class
has 89 distinct `request_hash` values in total, so at most 89 distinct request
bodies can exist for it, not the 190 that were quoted, and only 17 production
calls in that class reported 17,975, not 73. The deleted directory held a
bearer credential in its recorded request headers, which is why it was removed.

What is not established: what makes the provider count the same request shape
two ways. The evidence above shows the split is not explained by the request
size, and it points at the provider's cached-prefix accounting, but it
does not identify a provider-side trigger, and it does not exclude every
possible contribution from request content: the split groups do contain
different request hashes, and the fingerprint fields that differ are exactly
the ones that track the conversation content. Treat the table as the
reproducible measurement and the spread as a known provider-side uncertainty of
the same order (108 tokens on a ~17,900-token prompt is about 0.6%). The spread
is small next to the differences the table is comparing, so it does not change
their ordering, but it does mean a single run can read up to 108 tokens above
the value shown.

The overlay is a separate file because jcode reads it as its own layer. It is
layer 5 of the prompt stack, and jcode v1.8.0 reads it from
`./.jcode/prompt-overlay.md` or `~/.jcode/prompt-overlay.md`
(`crates/jcode-base/src/prompt.rs:418-423`). The swarm prompt is read when a
session starts, so changing it affects the next session, not the current one
— new agents load it immediately and running agents keep their captured copy
(`docs/SYSTEM_PROMPT_CONFIG.md:51-54`).

The reload rule on v1.8.0 is the same for both files: **prompt edits take
effect for new sessions only**, because a running session keeps the prompt it
captured (`docs/SYSTEM_PROMPT_CONFIG.md:47-48`). Editing the overlay
mid-session does not change the prompt the running session already has.

That difference is real, not documentation drift, and it used to run the other
way. On v0.99.1 — a historical observation, not re-verified against v1.8.0 —
the overlay was re-read from disk on every turn. The swarm prompt was baked
into the `swarm` tool description when the tool registry was built, so within
one session the description stayed fixed: editing the file mid-session did
not change the description that session already had.

A worker spawned later does not inherit that. A worker gets a **fresh tool
registry** of its own when it starts
(`crates/jcode-app-core/src/server/headless.rs:72`), so it reads the files
from disk at that moment. Editing a file therefore changes what a *future*
worker gets, while the coordinator that spawned it keeps what it started
with. Verified on v0.99.1 — a historical observation, not re-run on v1.8.0:
stamping a marker into the live file left the running session's tool payload
byte-identical, while a worker spawned immediately afterwards reported the
marker in its own swarm tool description.

The Skill is loaded only when an agent asks for it, which is why it can be
long (the prompt carries an `# Active Skill` block only for the activated
one, `crates/jcode-base/src/prompt.rs:433-447`; the activation tool is
`skill_manage`, `crates/jcode-app-core/src/tool/mod.rs:564`). It is also the
file most likely to be read by a worker that was handed a
brief, so a brief should say which section of it governs the task.

## The craft skills

The swarm skill owns the process: what a lane does, in what order, and what
its report has to carry. The craft is a second layer, one Skill per role and
one per language, and a lane loads only the Skills its assignment names.

| Skill | What it holds |
| --- | --- |
| `swarm-craft-shared` | the core every lane works by: the three checks, the pieces that shape the code, and the same piece in another stack |
| `swarm-craft-developer` | how a Developer names the target, shapes the change, and proves it as it goes |
| `swarm-craft-tester` | how a Tester chooses the oracle, makes the check discriminate, and reports honestly |
| `swarm-craft-reviewer` | how a Reviewer reads the change as a claim and hunts the check that cannot fail |
| `swarm-craft-python` | the Python pieces: the idioms, the version floors and the traps |
| `swarm-craft-java` | the Java pieces |
| `swarm-craft-go` | the Go pieces |
| `swarm-craft-typescript` | the TypeScript pieces |
| `swarm-craft-rust` | the Rust pieces |

Each one is a directory under `config/skills/` holding a `SKILL.md`, which is
the shape the installer already copies: `install` globs
`config/skills/*/SKILL.md` and writes each to `~/.jcode/skills/<name>/SKILL.md`,
so a flat directory per Skill needs no change to the scripts. A nested layout,
one directory holding all nine craft files, would install none of them.

The craft is additive. It holds the craft of a role, not a rule about it: a
piece that cannot be checked is advice, and the process skill stays the place
a rule lives. Each craft Skill's frontmatter carries a name and a description,
the two keys the process skill uses.

They were ported from the DSH plugin that ships the same craft for another
host. The bodies are that plugin's, with the references that named a file in
that layout rewritten: `shared.md` became `swarm-craft-shared`,
`languages/<language>.md` became `swarm-craft-<language>`, and "this file"
became "this Skill". Four more changes came with the port: a sentence that
opened with the name of a file now opens with a capital; the one place that
said "the skill" now names `swarm-engineering`, because ten skills live here
and "the skill" would have been ambiguous; one description says "the role
Skills apply" where the plugin said "the role files apply"; and one paragraph
in the core Skill was reworded, because `languages/` no longer exists and each
language is now its own Skill. No rule about the craft was added, dropped, or
reworded: the reworded paragraph carries the same rule, that a language grows
without the core growing with it, and its added clause states the new layout.

### The craft skills' bytes

| Skill | Ceiling | Size now | Headroom |
| --- | --- | --- | --- |
| `config/skills/swarm-craft-shared/SKILL.md` | 15,500 | 12,766 | 2,734 |
| `config/skills/swarm-craft-developer/SKILL.md` | 8,000 | 7,463 | 537 |
| `config/skills/swarm-craft-tester/SKILL.md` | 7,500 | 6,756 | 744 |
| `config/skills/swarm-craft-reviewer/SKILL.md` | 6,000 | 5,702 | 298 |
| `config/skills/swarm-craft-python/SKILL.md` | 10,000 | 9,329 | 671 |
| `config/skills/swarm-craft-java/SKILL.md` | 10,500 | 9,798 | 702 |
| `config/skills/swarm-craft-go/SKILL.md` | 12,000 | 11,474 | 526 |
| `config/skills/swarm-craft-typescript/SKILL.md` | 11,000 | 10,471 | 529 |
| `config/skills/swarm-craft-rust/SKILL.md` | 11,500 | 10,893 | 607 |

Each ceiling is the size that file weighed when it was ported, rounded up to
the next 500 bytes, on the same rule the three tiers use. The nine Skills
weigh 84,652 bytes together, and they are not always-on: a lane loads three of
them, the core, the role, and the language in play.

The pointer in the process Skill's section 10 costs 996 bytes. The Skill is
now 31,685 bytes: under the 36,000-byte target it was held above, and under
the 37,500-byte ceiling the tier table records. The compression pass brought
the Skill back under that target, and the pointer is paid for out of the
space the pass gave back.

## Bounded swarm investigation

The three prompt files carry one shared safeguard: a swarm lane must be
finite, and the coordinator must enforce that.

The failure this prevents is specific. A worker given a broad brief does not
repeat the same command. It keeps *refining* and *broadening* the candidate
space, adding a target after each answer, and the lane never ends on its own.
In a corpus of 168 coordinator-spawned lanes, 27 were investigation lanes.
Their completed runs spanned 2 to 202 tool calls, with a median of 70, and
several ran far past the point where their target list was already covered.

A raw tool-call cap does not fix this, because the cap cannot distinguish a
worker that is still productively searching from one that has already
finished. The safeguard is therefore split in two.

**The worker side** decides when its own investigation is over, using four
named thresholds rather than a judgement call. The first match wins:

| Threshold | Meaning |
| --- | --- |
| Target exhausted | Every item in the target set has a verdict. An item already implemented is a completed check, not a gap. |
| Verdict established | Every acceptance criterion has a conclusion that names its source: a file and a line, or a command and its output. |
| Budget reached | The tool-call budget is spent. Report what is done, mark the rest unverified, stop. |
| Blocked | The next question needs access the worker does not have. Report the blocker, do not widen the search. |

**A lane that is blocked at the budget ends on "blocked", not "budget reached".**

A new question reopens a closed investigation only when it could change a
verdict already reported, contradicts evidence already collected, or covers
an acceptance criterion never checked. "It would be nice to confirm" is not
one of them.

The default budget is 20 tool calls, which fits a focused single-target lane.
It bounds the *investigation* phase only. A lane that implements code and
runs tests is not an investigation lane, and capping it would truncate real
work. The coordinator sets a larger number before dispatch when it expects a
wide lane.

**The coordinator side** enforces the bound, because a brief is a request and
a worker that has already met its criteria will not stop on request alone.
The escalation order is fixed:

1. Check the lane with `swarm list`, which reports the workers' status.
   (`swarm list` is a `swarm` sub-command —
   `crates/jcode-app-core/src/tool/communicate.rs:502-511`; v1.6.0 changelog:
   *"Swarm waits show which workers are still running instead of reporting a
   timeout, and departed workers show their final status."*)
2. `swarm message` the lane, asking for what it has with the rest marked
   unverified. Name the requirement it still owes, and say it must not open
   new targets.
3. Do not repeat the message. A worker that ignored one request to wrap up
   has shown it will not honour a soft instruction.
4. `swarm stop` the lane. The coordinator owns its own spawned workers, so
   this works without `force`. `force` is for sessions this coordinator did
   not spawn, and it refuses otherwise by design. (`swarm stop` is a `swarm`
   sub-command — `crates/jcode-app-core/src/tool/communicate.rs:502-511`;
   v1.0.3 changelog: *"Coordinator interrupts in swarms now stay scoped to
   the addressed session."*)
5. Record the loss in the todo row: which targets were completed, which were
   left unverified, and that the remainder is not covered.

A stopped worker frees its concurrency slot
(`crates/jcode-app-core/src/server/comm_session.rs:707-729`), and a departed
worker shows its final status (v1.6.0 changelog, above), so a stopped lane is
a partial result rather than a total loss. The unwritten remainder is still
lost, which is why stopping is the last step and not the first.

The three files that carry this:

| File | What it holds |
| --- | --- |
| `config/prompt-overlay.md` | Section 2.2.1 and 2.2.2 hold the thresholds and the budget. Section 12.8 holds the escalation order. |
| `config/swarm-prompt.md` | The brief fields that keep a lane finite, and the same escalation order. |
| `config/skills/swarm-engineering/SKILL.md` | Section 2.3.1 and 2.3.2 hold the thresholds and the budget. Section 11.1 holds the escalation order. |

The overlay and the swarm prompt are always-on in every session, including
spawned workers, so the worker side reaches a worker that never loads the
Skill. The Skill carries the same rules in more detail for a worker that does
load it.

## Bounding the read phase of a direct task

The safeguard above bounds a *delegated* lane, because a brief carries the
bound. A direct task has no brief, so nothing bounded its read phase. That is
where the same failure appeared, and it was the larger half of it.

The evidence, from a corpus of 334 sessions with at least 20 messages, 191 of
them root sessions and 143 swarm workers. Every figure in the table below is a
measurement of this repository's own corpus of sessions, not a budget:

| Measurement | Value |
| --- | --- |
| Sufficiency declarations ("I have the design. Let me ...") followed by a tool call | 1,953 |
| Of those, in root, primary sessions rather than delegated lanes | 78% |
| Of those, followed by another read, search, or browse | 77% |
| Read-tool calls that repeated a path already read in full earlier in the same session | 43% of 7,269 |
| Sessions containing at least one repeated read | 44% |
| Tool calls before the first mutation, median | 39 |
| Sessions whose first mutation came after more than 60 calls, measured in that corpus | 31% |
| Tool calls *after* the last mutation, median | 14 |
| Worst observed tail after the last mutation | 774 calls, with the target change unimplemented |

That last row is the clearest signal. A session that reads for 774 calls after
its last file write is not verifying anything. Its read phase never ended. The
session in question did make a handful of file writes, but none of them were
the change it was asked for, so the tail was not verification of anything.

The three prompt files now close this in two parts.

**The end event binds the next action.** The end of an investigation is a
state, not a sentence the agent writes. A threshold is met, the phase is over,
and the next call is bound whether or not the agent says so. The next call is
one of four: the implementation action the end event was about, a validation
or test action, a plan or todo write when the task asked for one, or the
report. It must not be another read, search, or browse of the same subject.
One exception per phase, and only before the budget is spent: when a named
acceptance criterion is still unanswered, one targeted read that answers it is
allowed, and that read is the last of the phase. The same rule governs a
declaration of incompleteness ("I have the implementation shape, but I need to
check the migration"): it licenses exactly one read with a named target, and a
second read is not licensed. A second request for another look is an
escalation, not a read.

**A direct task has a frozen target set and a budget.**
The target set is frozen when it is written, and it is written before the
first read. Each item is a path and the question that path answers: the
acceptance criteria and their source, the files the change touches, the
conventions to follow, and the risk that could change the approach. When every
item has a verdict, the read phase is over. A question that appears later is an
uncovered item, or one logged target-set change, which counts against the
budget. Broadening the target set after the verdict is established, beyond that
one logged change, is a reportable failure, not diligence.

The end criterion is countable in both phases. Every target item and every
acceptance criterion ends with a conclusion that names its source: a file and
a line, or a command and its output. A phase ends on its deliverable, not on a
write. A todo, a plan, or a scratch file is not a deliverable and does not end a
phase.

Five limits follow from the target set:

- A named section, category, or file is the scope. Reading the whole
  specification because a section of it was named is scope expansion.
- The second read of a path needs a reason and the third stops it. The count
  is by path, not by call, so a slice, a grep, or a search over a path already
  read in full counts as a read of that path. A failed or empty read is not
  retried: the agent says what it tried, what it got, and moves on.
- The first obligation after the target set is answered is a write, not a
  re-read. Edit, test, or report.
- The soft default is 45 tool calls before the first edit, scaled at 5 tool
  calls per target item, with a floor of 20 and a cap of 45. The budget is set
  before the work starts and does not change while it runs. A lane does not
  raise its own budget: only a coordinator raises one, and only before it
  dispatches the work. A root with no assignment sets its own before its
  first read, from its own target set. At the budget the report is the only
  remaining action. The corpus median before the first mutation was 39 calls,
  and the default sits above it.

The tail after the last mutation is named as well. It is a verification phase,
not a research phase.

| File | What it holds |
| --- | --- |
| `config/prompt-overlay.md` | Section 2.2.3 states the end event and the calls it allows. Section 2.2.4 bounds the read phase of a direct task. |
| `config/swarm-prompt.md` | The coordinator's own read phase, and the target list, the evidence budget and the stop condition in the brief contract. |
| `config/skills/swarm-engineering/SKILL.md` | Section 2.3.3 carries the end event for a worker, section 2.3.4 the re-read rule, and section 11 the coordinator's own read phase. |

These are model-guidance rules, not runtime safeguards. Jcode's tool schemas
(`crates/jcode-app-core/src/tool/mod.rs:637-666`) cannot tell an agent it
read a file it already read, and the prompts cannot hard-stop a read. What
they do is make the intended transition explicit and give the agent a number
to check itself against. A tool-call cap in the runtime would be a different
mechanism and is not claimed here.

## Bounding the verification phase

The read phase got a target set, a budget, and an end event that binds the
next call. The tail after the last write got a name and nothing else, and the
tail is where the worst row of the corpus sits: 774 calls after the last file
write, with the target change unimplemented. A name is not a stopping
condition, so the defect was still reachable after the fix.

The verification phase ends at the first of four conditions.

| Condition | What it means |
| --- | --- |
| Criteria checked | Every acceptance criterion has been checked, and the evidence recorded. |
| A check that cannot fail | A check that passes whatever happens is not evidence. Repair it, run it once, move on. |
| A question that could change the result | The remaining question is worth a call only if its answer would change what is delivered. That is implementation work, not verification: make the change, then verify the criterion it affects. If it cannot, it is not a reason to keep verifying. |
| The budget reached | The budget is spent. Report what was verified, and mark the rest unverified. |

The verification phase has a target set too, and it is the acceptance criteria:
one check per criterion, the same list the read phase was bounded by, read as
checks. Re-reading the file you just wrote is not verification, because a
check that verifies a change is the check that exercises it. And the report is
the last call, not the next one.

The verification phase runs the project's own checks. A criterion those
checks cannot falsify is reported as unverifiable, not replaced by a new
oracle, a mutation test, or a side experiment. Files under scratch/ are neither
a deliverable nor evidence.

The verification phase has its own budget: 2 tool calls per acceptance
criterion, capped at 20, set before the phase starts. A criterion the phase
did not check is named in the report.

In the same corpus, the median session made 14 tool calls after its last
mutation. A report that names the criterion it did not check is more useful
than one that claims everything was checked.

| File | What it holds |
| --- | --- |
| `config/prompt-overlay.md` | Section 2.2.5 bounds the verification phase. |
| `config/swarm-prompt.md` | The coordinator's own tail, and the lane's acceptance criteria as its verification target set. |
| `config/skills/swarm-engineering/SKILL.md` | Section 2.3.5 carries the same rule for a worker, with the developer and tester exit criteria and a coordinator bullet in section 11 pointing at it. |

The same limit applies as before: these are model-guidance rules, not runtime
safeguards, and the prompts cannot hard-stop a read.

## The rules as cards

Each card names the audience it binds, what fires it, what ends it, its
exception, its enforcer, and the file and section that state it. The ten
rules, in order: threshold, budget, end event, closed set, one exception,
frozen target set, re-read rule, verification phase, lane conclusion, brief
completeness.

| Rule | Audience | Trigger | End | Exception | Enforcer | Where it is stated |
| --- | --- | --- | --- | --- | --- | --- |
| Threshold | both | One of four thresholds is met: target exhausted, verdict established, budget reached, or blocked. | The investigation ends; the next call is bound by the closed set. | none | The report names the threshold; the coordinator checks it against the target list and budget. | `config/prompt-overlay.md` section 2.2.1 and `config/skills/swarm-engineering/SKILL.md` section 2.3.1, both titled "Evidence Thresholds" |
| Budget | both | Each budget is written down when its phase starts: the direct task's read budget, 45 tool calls scaled at 5 tool calls per target item with a floor of 20 and a cap of 45, set before the first read; an investigation lane's 20 tool calls, set before the work starts; the verification budget, 2 tool calls per acceptance criterion capped at 20. | The budget is spent; the report is the only action left. | The one exception is licensed before the budget is spent. | The brief carries the number; only a coordinator raises one, before dispatch. The coordinator's own read phase follows the same rules. | `config/prompt-overlay.md` section 2.2.2 and `config/skills/swarm-engineering/SKILL.md` section 2.3.2, both titled "Tool-Call Budgets"; the skill's read budget is in section 11 and its verification budget in section 2.3.5; `config/swarm-prompt.md`, brief contract, evidence budget, and the coordinator's own read phase for its 45-call read budget |
| End event | both | A threshold is met. The end event does not wait for an announcement: an agent that met a threshold is bound whether or not it says so. | The phase ends; the next call is bound. | none | The report records the end event; the coordinator checks the next call. | `config/prompt-overlay.md` section 2.2.3 and `config/skills/swarm-engineering/SKILL.md` section 2.3.3, both titled "The End Event Binds the Next Action"; `config/swarm-prompt.md`, the coordinator's own read phase |
| Closed set | both | The end event has happened. | The next call is one of four: the implementation action the end event was about, a validation or test action, a plan or todo write when the task asked for one, or the report. | one targeted read that answers a named acceptance criterion | The report shows the next call; the coordinator stops a lane that reads. | `config/prompt-overlay.md` section 2.2.3 and `config/skills/swarm-engineering/SKILL.md` section 2.3.3, both titled "The End Event Binds the Next Action"; `config/swarm-prompt.md`, the coordinator's own read phase |
| One exception | both | A named acceptance criterion is still unanswered when the end event happens. The same rule governs a declaration of incompleteness. | One more targeted read answers it, and that read is the last of the phase. A second request for another look is an escalation, not a read. | none | The report names the criterion and the read; the coordinator takes the escalation. | `config/prompt-overlay.md` section 2.2.3 and `config/skills/swarm-engineering/SKILL.md` section 2.3.3, both titled "The End Event Binds the Next Action"; the precondition that the budget is not yet spent is stated in section 2.2.2 and section 2.3.2, where the budget lives; `config/swarm-prompt.md`, brief contract, evidence budget |
| Frozen target set | both | Before the first read the target set is written. Each item is a path and the question it answers: the acceptance criteria and their source, the files the change touches. | Every item has a verdict, or the item is listed as uncovered in the report. | one logged target-set change, which counts against the budget; broadening the target set after the verdict is established, beyond that one logged change, is a reportable failure, not diligence | The brief carries the target list; the report lists the items not covered; the coordinator stops a widened set. | `config/prompt-overlay.md` section 2.2.4 Bounding the Read Phase of a Direct Task; `config/swarm-prompt.md`, brief contract, target list; `config/skills/swarm-engineering/SKILL.md` section 2.3.1 Evidence Thresholds |
| Re-read rule | both | A path is read again. The count is by path, not by call, so a slice, a grep, or a search over a path already read in full counts as a read of that path. | The third read of the same path stops it; the second read needs a stated reason. | one second read of the same path, with a stated reason | The report records the reads; the coordinator stops the third. | `config/prompt-overlay.md` section 2.2.4 Bounding the Read Phase of a Direct Task; `config/skills/swarm-engineering/SKILL.md` section 2.3.4 No Third Read of the Same Path; `config/swarm-prompt.md`, the coordinator's own read phase |
| Verification phase | both | The deliverable is written. The target set is the acceptance criteria, one check each, run as the project's own checks. | The first of four conditions: criteria checked, a check that cannot fail, a question that could change the result, or the budget of 2 tool calls per acceptance criterion reached. | none | The report names each criterion checked and each left unverified. | `config/prompt-overlay.md` section 2.2.5 and `config/skills/swarm-engineering/SKILL.md` section 2.3.5, both titled "Bounding the Verification Phase"; `config/swarm-prompt.md`, the coordinator's own tail |
| Lane conclusion | lane | The lane ends on one of the four thresholds: target exhausted, verdict established, budget reached, or blocked, and the worker names the one that ended it. An open question becomes a coordinator task only when it affects a declared acceptance criterion. | The lane ends with a conclusion and the items it did not cover. | none | The coordinator closes the lane and records the uncovered items in the todo row. A lane ending on "budget reached" or "target exhausted" is a completed lane with a reported gap; one ending on "verdict established" is a completed lane; one ending on "blocked" is a completed lane with a reported blocker. | `config/prompt-overlay.md` section 12.6 Investigation Management and section 12.8 Enforcing a Lane's Bound; `config/swarm-prompt.md`, brief contract, stop condition; `config/skills/swarm-engineering/SKILL.md` section 11.1 Stopping a Lane That Overran Its Brief, for a lane stopped at its bound |
| Brief completeness | root | A brief is written for a lane. | The brief carries the role and objective, the scope, the evidence, the acceptance criteria, the validation, the ownership, the dependencies, the report contract, the target list, the evidence budget and the stop condition. A brief without a target list, an evidence budget, or a stop condition is not ready to dispatch. | none | The coordinator names the missing field instead of assuming it. | `config/prompt-overlay.md` section 12.5 Assignment Brief; `config/swarm-prompt.md`, brief contract |

## Native review surfaces

`[autoreview]` and `[autojudge]` are set to `enabled = true` in
`config/config.toml`. What that buys you on jcode v1.8.0 is narrower than it
looks, so the repo documents it precisely rather than promising an automatic
review that does not arrive.

`enabled` seeds the session flag and nothing else. The automatic end-of-turn
trigger is `maybe_trigger_autoreview_local`, and its judge twin
`maybe_trigger_autojudge_local` — and **both return early when the app is a
wire-connected client**
(`crates/jcode-tui/src/tui/app/commands_review.rs:937-938` and `:950-951`).
They are called at the end of the **local** turn path
(`crates/jcode-tui/src/tui/app/turn.rs:1658-1659`) and launch a headed
reviewer window (`crates/jcode-tui/src/tui/app/commands_review.rs:850-857`).
The product TUI is such a client, so the trigger never fires in the product
TUI. The result:

| Surface | What actually happens on v1.8.0 |
| --- | --- |
| `/autoreview status` | Reports the flag, which reads `enabled` from the config |
| `/autoreview on`, `/autoreview off` | Set or clear the session flag; the trigger still does not fire in the product TUI |
| `/autoreview now`, `/autojudge now` | Launch a reviewer or judge on demand, in the TUI |
| `/autojudge status`, `/autojudge on`, `/autojudge off` | The same, for the judge |
| `/review`, `/judge` | Launch a one-shot review or judge session, in the TUI |
| Automatic end-of-turn trigger | Does not fire in the product TUI |

Those commands are real in both modes: the local path and the remote path
both dispatch them
(`crates/jcode-tui/src/tui/app/commands_review.rs:985-1106`;
`crates/jcode-tui/src/tui/app/remote/key_handling.rs:849-968`;
`crates/jcode-tui/src/tui/app/input_help.rs:103-107`).

On demand means the command does not wait for the end-of-turn trigger. In the
product TUI the launch happens straight away when no turn is running, and is
queued until the current turn finishes when one is.

Verified two ways. Observed on v0.99.1 — a historical observation, not
re-run on v1.8.0: a headless `jcode run` in a fresh repository produced only
the requested root session, and the session flags stayed unset; in the TUI,
`/autoreview status` reported enabled while normal turns, turns after
tracked-file changes, and a turn after an explicit `/autoreview on` all
produced no review or judge child session. Confirmed in the v1.8.0 source,
where the trigger checks `app.is_remote`, the flag that marks a
wire-connected client, and returns before launching
(`crates/jcode-tui/src/tui/app/commands_review.rs:937-938`, `:950-951`) — the
same conclusion the historical v0.99.1 source gave.

The remote path assigns `app.autoreview_after_current_turn` and
`app.autojudge_after_current_turn` instead
(`crates/jcode-tui/src/tui/app/remote/input_dispatch.rs:157-158`), and nothing
reads those two fields: they are declared at
`crates/jcode-tui/src/tui/app.rs:1814-1816`, initialised at
`crates/jcode-tui/src/tui/app/tui_lifecycle.rs:661-662` and `:1197-1198`,
and read nowhere else.

The local turn path is not dead code. `jcode ambient run-visible` builds a
local app, not a wire-connected client, so the end-of-turn trigger does fire
there. The ambient
runner spawns that command when `[ambient] visible = true`
(`crates/jcode-app-core/src/ambient/runner.rs:1091`); a `visible = false`
cycle runs headless in-process
(`crates/jcode-app-core/src/ambient/runner.rs:915-931`). This repo sets
`visible = false`, so ambient cycles run headless and stay outside it.

Headless runs are a separate case: `jcode run`, swarm workers, and headless
ambient cycles have no TUI turn path at all, so the trigger cannot fire there
either.

All of these are client-side TUI commands. A worker or a headless agent cannot
type them into your composer, and no tool exposes them to the model. When an
agent needs independent verification it asks for it in its report, and you run
the command.

The one-shot children are created with `autoreview_enabled` and
`autojudge_enabled` set to false, so a review does not spawn a review of
itself (`crates/jcode-tui/src/tui/app/commands_review.rs:683-684`, `:722-723`).

What v1.8.0 added is not a code review but a **runtime nudge**: a long-running
background task gets an elapsed-runtime review prompt once it passes the
five-minute mark, and again while it keeps running
(`crates/jcode-app-core/src/server/background_tasks.rs:212-221`; v1.0.0
changelog: *"Long-running background tasks now trigger a one-time review
after five minutes."*; v1.7.0: *"repeated elapsed-time reviews for long
background tasks."*). That is a runtime-diagnosis prompt, not an independent
review of the work.

This is why the overlay, the skill and `swarm-prompt.md` all tell the agent not
to assume the flag produced a review. The skill asks for the review with
`/autoreview now` or `/review`; the overlay says in its report that
independent verification is required and lets the user run `/autoreview now`;
`swarm-prompt.md` says the commands are typed by the user and names the review
in the report.

## Install

```bash
git clone <this-repo> ~/Project/lazible-jcode
cd ~/Project/lazible-jcode
./scripts/install
```

Five phases: preflight, config, skills, verify, state. Preflight fails if
`~/.jcode/config.toml` is a symlink, because writing through it would corrupt
this repo. Verify ends with 7 checks, and the dry run says so too.

Preview first with `./scripts/install --dry-run`. It writes nothing, including
on a machine where `~/.jcode` does not exist yet, and it says what it *would*
do rather than claiming it did something.

The preview also predicts the real run. Preflight checks the same things in
both modes, so a `--dry-run` that reports success is a promise the real
install keeps. It fails the same way and with the same message when a path
is not creatable: a `~/.jcode` that is a regular file, a dangling symlink, or
a home directory that cannot be written to. A path that resolves inside the
repo is refused by the dry run too, with the same message and the same exit
code, so the preview never reports success for an install that is going to
refuse.

### The repo boundary

This repo holds the source of truth. Neither script may write into it or
delete from it, because a symlink in the way would turn a normal install into
repo corruption, or a normal uninstall into data loss.

So every path the scripts touch is resolved through any symlinks first and
checked against the repo before anything happens. `~/.jcode/config.toml`,
`~/.jcode/skills/`, the state directory and the state file are all covered,
in both `install` and `uninstall`.

Each skill's own directory is covered too, not just the skills directory that
holds them. A single skill directory symlinked into the repo is the same
hazard one level down, and it is a separate check: the skills directory can
resolve inside the repo while the skill inside it resolves back out, and only
checking both ends catches that.

The uninstaller asks a slightly different question, because `rm` behaves
differently from a write. `rm -rf` does not follow a final symlink: it
removes the directory *entry*. So the uninstaller checks both where the
path points and where the entry lives, which is the resolved parent plus
the literal last component.

The two disagree in exactly the dangerous shape:

```
~/.jcode/skills              -> <repo>/config/skills
<repo>/config/skills/<skill> -> a directory outside the repo
```

The skill target resolves outside the repo, so a check that only asks
where the path points sees nothing wrong. But the entry `rm` would delete
is the repo's own `config/skills/<skill>`, because the parent
`~/.jcode/skills` *is* `<repo>/config/skills`. The uninstaller now
refuses this shape, exits non-zero, and removes nothing:

```
[uninstall] ERR: /home/you/.jcode/skills/swarm-engineering lives inside this repo
[uninstall] ERR: uninstall refuses to remove it. Fix the symlink first:
[uninstall] ERR:   rm /home/you/.jcode/skills/swarm-engineering && mkdir -p /home/you/.jcode/skills/swarm-engineering
```

The check runs before the first `mkdir`, not when the write happens. A
refusal therefore leaves the repo byte-identical and creates nothing on the
way out. `uninstall` checks every path it intends to remove up front, so a
refusal cannot leave a half-finished uninstall behind with the state file
already gone and the config still present.

If a path does resolve into the repo, the scripts say so and tell you how to
fix it:

```
[install] ERR: /home/you/.jcode/skills resolves inside this repo
[install] ERR: install refuses to touch it. Fix the symlink first:
[install] ERR:   rm /home/you/.jcode/skills && mkdir -p /home/you/.jcode/skills
```

A sibling directory whose name merely resembles the repo is not a match. The
check compares resolved paths, so `~/Project/lazible-jcode-backup` is fine.

### Running it twice

A second install with nothing changed is a no-op. The config, the skills and
the state file are all left byte-identical, and `state.json` keeps the
timestamp of the install that actually wrote it rather than the time the
script last ran.

The timestamp only moves when the config or the skill list actually changed.
So `installed_at` means "when this config was installed", which is what makes
it worth recording. Both triggers are checked: adding or removing a skill
moves the timestamp even when the config is untouched.

Check the current state without touching anything, using
`./scripts/install --check`. It runs the same 7 checks and writes nothing at
all, not even the state file. Unlike `--dry-run`, which previews an install
and skips verification, `--check` actually verifies.

Prompt drift is reported as a warning, not a failure. `install` never writes
`prompt-overlay.md` or `swarm-prompt.md`, so drift is not something a run of
`install` can fix, and a successful install should not report failure over it.
Under `--check` the question is whether anything at all is off, so drift exits
non-zero there.

The warning names the file that drifted, not just the pair, the same way the
skills check names the skill that drifted:

```
  WARN prompt-overlay.md / swarm-prompt.md vs live (differ: swarm-prompt.md)
```

A warning that only said "one of these two differs" would leave the reader
diffing both to find out which one, when the fix is a single copy per file.

## Editing

The repo is the source of truth for `config.toml` and the skills. Change the
repo, then run `./scripts/install`.

```bash
$EDITOR config/config.toml && ./scripts/install
```

Skills in this repo are rewritten on every install, so a hand-edited copy under
`~/.jcode/skills/` cannot drift. `--check` compares the installed skills
against the repo the same way it compares the config, so a skill whose content
has drifted is reported rather than passed over.

The two prompt files go the other way. `~/.jcode/prompt-overlay.md` and
`~/.jcode/swarm-prompt.md` are edited live; the copies in `config/` exist for
review, and `install` only checks them against live rather than overwriting
live. If they drift, copy the live file back:

```bash
cp ~/.jcode/prompt-overlay.md config/prompt-overlay.md
cp ~/.jcode/swarm-prompt.md   config/swarm-prompt.md
```

The two files are not peers in jcode v1.8.0. The overlay is layer 5 of the
system prompt, project `./.jcode/prompt-overlay.md` then global
`~/.jcode/prompt-overlay.md`
(`crates/jcode-base/src/prompt.rs:418-423`), while the swarm routing prompt
is a file of its own, `.jcode/swarm-prompt.md`, editable in the TUI with
`/swarm-prompt` (`docs/SYSTEM_PROMPT_CONFIG.md:51-54`). Neither is a layer
the other can displace: see
[Where this repo diverges from the shared lineage](#where-this-repo-diverges-from-the-shared-lineage).

`swarm-engineering` and the nine craft skills exist only here. jcode does
not ship them, so this repo is their only source. Keep them under
`config/skills/` and do not delete one, or you lose the skill.

Every directory under `config/skills/` that holds a `SKILL.md` is a skill this
repo owns, and the installer and the uninstaller both work from that list. Add
a skill by adding the directory; nothing has to be registered anywhere else.
A directory under `config/skills/` without a `SKILL.md` is not a skill, so it
is ignored. A skill under `~/.jcode/skills/` that this repo does not own is
left alone by the uninstaller.

That rule matches how jcode v1.8.0 discovers a skill: a skill is a directory
holding a file named exactly `SKILL.md`
(`crates/jcode-base/src/skill.rs:492-510`), whose front-matter carries
`name` and `description` (`crates/jcode-base/src/skill.rs:585-592`,
`:671-672`), and `~/.jcode/skills` is the global root with the highest
precedence of the three (`crates/jcode-base/src/skill.rs:283`, `:291-296`).

A repo may ship no skills at all. `config/skills/` does not have to exist, and
a repo without it installs cleanly and records an empty skill list.

## Not managed here

- the jcode binary, install it separately
- MCP servers, they live in `~/.jcode/mcp.json`
- `~/AGENTS.md`, yours to edit
- everything else under `~/.jcode`, including runtime state and goal history

Every one of those is something the scripts never write and never remove.
The paths are now confirmed one by one against the v1.8.0 tree. The home
itself is `~/.jcode`, which `JCODE_HOME` moves
(`docs/SYSTEM_PROMPT_CONFIG.md:30`;
`crates/jcode-storage/src/lib.rs:164-169`); the global `~/AGENTS.md`
(`crates/jcode-base/src/prompt.rs:977-980`); the skills root
`~/.jcode/skills` (`crates/jcode-base/src/skill.rs:291-296`); the config
file `~/.jcode/config.toml`
(`crates/jcode-base/src/config/config_file.rs:24-27`); the sessions
directory `~/.jcode/sessions/`
(`crates/jcode-app-core/src/server/runtime_ssh_sessions.rs:29`); the global
goal directory `~/.jcode/goals/global/`
(`crates/jcode-base/src/goal.rs:526-527`); the running-server registry
`~/.jcode/servers.json` (`crates/jcode-base/src/registry.rs:5`); and the
global MCP config `~/.jcode/mcp.json`
(`crates/jcode-base/src/mcp/protocol.rs:723-731`). `~/.local/bin/jcode` is
the launcher path on Unix only — Windows installs to
`%LOCALAPPDATA%\jcode\bin`
(`crates/jcode-build-support/src/paths.rs:378-404`). A skill directory this
repo does not own is left alone. A suite
that used to plant one artifact per category and assert that both the install
and `uninstall --full` left every one of them byte-identical is in the file
history at commit `39ce723`.

`~/.jcode/servers.json` is not the MCP config, despite the file name
being adjacent to it. It is the registry of *running* jcode servers, one
entry per server with its socket path, pid and git hash
(`crates/jcode-base/src/registry.rs:5`). The MCP server list is
`~/.jcode/mcp.json`, which jcode reads as its own global MCP config
(`crates/jcode-base/src/mcp/protocol.rs:723-731`). Neither file is touched
here.

Earlier versions of this repo installed helper CLIs to `~/.local/bin` and
orchestrator prompts to `~/.local/share/jcode-orchestrate/`. This repo no
longer manages them; all of them have since been deleted from the machine, and
`uninstall` never touched them.

The repo side of that is checkable: those paths are gone from the repo, and
the git history shows the commit that removed them (`c330070`, "chore: clean
legacy docs and tools"). The machine side is historical: it describes what
happened on the machine this repo was developed on, and nothing in this repo
can verify another machine's `~/.local/bin`.

The `[hooks]` block that referenced two of those CLIs is gone too. Nothing now
gates a remote push or a commit on an `ambient/*` branch, and the
`~/.jcode/audit.log` trail those hooks maintained has been deleted with the
script that wrote it: jcode v1.8.0 has no such path of its own, and the
config now carries jcode's own hook surface as a table with every hook left
unset.

Hooks are not a jcode v1.8.0 feature this repo is avoiding — they are live
and one of them can veto a tool call. What is gone is this repo's own hook
block; see
[Hooks are live, and `pre_tool` can veto](#hooks-are-live-and-pre_tool-can-veto).

## Uninstall

```bash
./scripts/uninstall --dry-run   # preview
./scripts/uninstall             # removes state.json only
./scripts/uninstall --full --yes  # also config.toml and this repo's skills
```

The jcode binary and `~/AGENTS.md` are never removed. `--full` does remove
`~/.jcode/skills/swarm-engineering/` and the nine `~/.jcode/skills/swarm-craft-*/`
directories. jcode does not ship those skills, so this repo is their only
source. To get them back, run `./scripts/install`.

A refusal to touch the repo is checked before anything is removed, so
`uninstall` either removes the whole set or removes nothing.

## Verification

There is no automated verification in this repository. What there is:

```bash
./scripts/install --dry-run   # writes nothing, and predicts the real run
./scripts/install --check     # 7 checks against the live install, writes nothing
./scripts/install             # the real install
./scripts/uninstall --dry-run
```

The two read-only modes disagree on purpose. The dry run previews an install
and skips verification; the check runs the verification and installs nothing.
The seven checks are that the installed config parses, that the shipped config
carries no key jcode v1.8.0 removed, that the installed config is a regular
file rather than a symlink, that it matches `config/config.toml`, that every
repo skill is installed, that the installed skills match the repo, and that the
two prompt files have not drifted from live. Drift is a warning on a normal
run and a failure under `--check`, because `install` never writes the prompt
files.

The check for removed keys is the one jcode cannot make for you. jcode ignores
an unknown config key silently, with no error and no warning, so a key that
v1.8.0 removed looks live and does nothing. The check reads the shipped
`config/config.toml` and fails when it carries one of the keys jcode v1.8.0
removed, naming the file and the key. It reads the shipped file rather than
the live one, because a live config that has drifted away from it is already
reported by the comparison above.

Two claims this README makes about the config were checked by the rounds that
wrote it, with tooling that is not part of this repository: that every key in
the file resolves to a field of the jcode v1.8.0 config types, and that the
three tiers still carry the 126 protected strings from the file history at
`39ce723`. The installer can run neither, because it holds no copy of
jcode's config types and no copy of the contract; it runs the seven checks
above, and those are the ones it can keep true.

A dry run that reports success is a promise the real install keeps. Preflight
checks the same things in both modes, and a refusal carries the same message
and the same exit code in both, so the preview never reports a success that
the real run is going to refuse.

### What this repository used to check

The gates are in the file history at commit `39ce723`, not in the tree:

| What it did | What it caught |
| --- | --- |
| `scripts/test`, 356 checks | the install and uninstall behaviour, the paths the scripts must not touch, the prompt content, the three size ceilings, the heading structure |
| `scripts/doc-check`, 193 checks | every claim this README makes about this repository's own behaviour |
| `scripts/prompt-contract` and `scripts/prompt-contract.json` | 126 protected strings and heading references across the three tiers: 64 in the overlay, 42 in the Skill, 20 in the swarm prompt |
| `scripts/prompt-verify` | the gate for a prompt compression: the contract, the ceilings, the headings, the rule check, and both suites |
| `scripts/inject-defect` | proof that the gates fail when they should: 7 of 7 injected defects caught, re-run at `39ce723` |
| `scripts/rule-drop`, `rule-inventory`, `rule-repair`, `measure-rule-tools` | a rule lost by a rewrite, and the measurement of how well those tools detect one |

The practical consequence is specific: **no gate in this repository can now
fail because a prompt tier lost a rule**, because no gate is in the tree. The
contract can still be replayed from the history — it is 126 rows, and the
current tree passes all 126 — so a rule loss is catchable by whoever runs it.
The rules that survived the compression pass are held by the words on this
page and by the files themselves. When a tier is edited, these are the parts
to read first:

- the four thresholds, the read budget and the verification budget, in
  `config/prompt-overlay.md` sections 2.2.1, 2.2.2 and 2.2.5, and in
  `config/skills/swarm-engineering/SKILL.md` sections 2.3.1, 2.3.2 and 2.3.5;
- the end event and the closed set of calls it allows, in overlay section 2.2.3
  and skill section 2.3.3;
- the frozen target set, in overlay section 2.2.4 and skill section 2.3.1, and
  the re-read rule, in overlay section 2.2.4 and skill section 2.3.4;
- the brief contract in `config/swarm-prompt.md`, and the heading numbers and
  titles that this README and the three prompt files point at.

`git show 39ce723:scripts/prompt-contract.json` returns the contract, and
`git show 39ce723:scripts/test` returns the suite, if either is wanted back.

## Requirements

- `jcode` on `PATH`, installed separately
- `bash`, `python3` 3.11 or newer (for `tomllib`)

The `python3` version is not a suggestion, and the installer checks it
before it writes anything. `tomllib` landed in Python 3.11, and the
installer parses the installed config with it. On an older `python3` the
install would copy the config, copy the skills, and only then fail its
own verification, leaving a half-finished install behind with no state
file. Instead, preflight refuses up front and the dry run predicts the
same refusal with the same message:

```
[install] ERR: python3 3.10 is too old; tomllib needs 3.11 or newer
[install] ERR: the installed config is parsed with tomllib, so an older python3 cannot install it
```
