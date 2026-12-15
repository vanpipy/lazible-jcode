# jcode v1.8.0 alignment: the gap table

Requirement of record: `.swarm/requirements/jcode-poke-alignment.md` (R-34).
Audit date: 2026-12-16. jcode source audited: `D:\project\jcode` at git HEAD
`0cc049e7e`.

**The question.** After the v1.8.0 divergence round (R1–R7) and the tier
compression, does `lazible-jcode` still need optimization? Every claim the repo
makes about jcode is audited against the jcode source. The repo's own README and
prompts are the thing under audit, so they are never the evidence: a verdict
needs a jcode `file:line` or a command's output.

**Verdict vocabulary.** `HOLDS` — the claim is true of v1.8.0 as written.
`WRONG` — the claim is false of v1.8.0. `STALE` — the claim was true of an
older jcode and no longer is. `ABSENT` — the claim names a surface jcode v1.8.0
does not have.

Every `WRONG`, `STALE` and `ABSENT` row below was fixed in this round and is
named in the commit that carries the fix. Nothing in this table is a guess: a
claim that could not be settled from source is marked `NOT-COVERED` with the
reason, and there are none.

**The tally.** 58 claims across C1–C6: 16 `WRONG`, 8 `STALE`, 1 `ABSENT`,
33 `HOLDS`. C7 adds 9 candidate surfaces: 3 the shipped tiers already name,
6 they do not.

---

## C1 — `config/swarm-prompt.md`: every claim about a jcode surface

The swarm prompt is the `swarm` tool's own description, so every sentence in it
is a claim about a jcode surface. All of it was audited.

| # | Claim under audit | Verdict | jcode evidence | Fix |
| --- | --- | --- | --- | --- |
| C1.1 | A worker inherits the coordinator's model unless `agents.swarm_model` sets another | HOLDS | `crates/jcode-config-types/src/lib.rs:601`; `crates/jcode-app-core/src/server/comm_session.rs:395-405` | none needed |
| C1.2 | A spawn's `model` overrides the configured model | WRONG as written — it was unqualified | `crates/jcode-app-core/src/tool/swarm_model_schema.rs` (`apply_swarm_model_policy`); a per-call model exists only when `agents.swarm_model_selection` is on and the model is an exact `agents.swarm_model_allowlist` entry | qualified in `config/swarm-prompt.md:4-5` |
| C1.3 | The override keeps the coordinator's auth route | WRONG — the coordinator's provider key and auth route carry over only for the coordinator's *own* model; a prefixed model brings its own provider | `crates/jcode-app-core/src/server/spawn_model_selection.rs:144-175` (`:148-151` "Honor it directly so spawned agents do NOT inherit the coordinator's model/auth") | corrected in `config/swarm-prompt.md:6-8` and `README.md:159-170` |
| C1.4 | A spawn that would run a different model is refused | HOLDS | `crates/jcode-app-core/src/server/headless.rs:152-162` | none needed |
| C1.5 | `agents.swarm_effort` pins effort, not per call | HOLDS, but the default was missing | `crates/jcode-app-core/src/server/spawn_policy.rs:13-20` (`DEFAULT_SWARM_WORKER_EFFORT = "low"`) | "unset effort is `low`" added at `config/swarm-prompt.md:10-11` |
| C1.6 | Every worker gets a fresh tool registry | HOLDS, but it was incomplete — a worker also gets the MCP tools for its working directory | `crates/jcode-app-core/src/server/headless.rs:72` (a fresh `Registry::new()`), `:78-89` (the MCP tools for its dir) | completed in `config/skills/swarm-engineering/SKILL.md:547-549` |
| C1.7 | Spawn modes are `visible`, `headless`, `inline`, `auto` | HOLDS | `crates/jcode-config-types/src/lib.rs:718-754`; `crates/jcode-app-core/src/tool/communicate.rs:728-730` | none needed |
| C1.8 | No end-of-turn review fires in the product TUI | HOLDS, but the wording was imprecise — the product TUI is a *wire-connected client*, and `App::is_remote` is not `is_ssh_remote()` | `crates/jcode-tui/src/tui/app/commands_review.rs:937-948`, `:950-961`; `src/cli/tui_launch.rs:215` (`App::new_for_remote_with_options`); `crates/jcode-tui/src/tui/app/mod.rs:2139` | reworded in `config/swarm-prompt.md:18-19`, `config/skills/swarm-engineering/SKILL.md:700-704`, `README.md:304`, `:967-970`, `:1003-1006` |
| C1.9 | Only the root session may spawn agents | HOLDS | `crates/jcode-app-core/src/server/comm_session.rs:1149-1155` | none needed |
| C1.10 | `spawn` rejects a missing or blank `label` | HOLDS | `crates/jcode-app-core/src/tool/communicate.rs:616-627` | none needed |
| C1.11 | jcode v1.8.0 has no requirement store, so the `todo` lane is the requirement of record | HOLDS | no requirement tool in the registry (`crates/jcode-app-core/src/tool/mod.rs:457-546`) | none needed |
| C1.12 | `agents.swarm_max_concurrent_agents` caps live workers, default 32, `0` unbounded | WRONG — `0` disables only the configurable guard; the hard 1,000-member ceiling still stands | `crates/jcode-config-types/src/lib.rs:664-665`; `crates/jcode-swarm-core/src/lib.rs:50` (`MAX_SWARM_MEMBERS`); `crates/jcode-app-core/src/server/comm_session.rs:707-729`, `:1175-1185` | corrected in `config/swarm-prompt.md:45-47`, `config/prompt-overlay.md:405-408`, `README.md:170-176` |
| C1.13 | The stall guard: `agents.swarm_stall_after_secs` (600), `agents.swarm_stall_nudge` (off) | HOLDS | `crates/jcode-config-types/src/lib.rs:670-685` | none needed |
| C1.14 | An open todo re-enters the model on every turn, and the four ways out | HOLDS | `crates/jcode-todo-policy/src/lib.rs:763-790`; `crates/jcode-todo-policy/src/followup.rs:301-358`, `:497-515`; `crates/jcode-app-core/src/tool/todo.rs:1059-1061`, `:1077-1095`, `:1200-1203` | none needed |
| C1.15 | `/poke off` is the user's switch | HOLDS | `crates/jcode-tui/src/tui/app/commands.rs:153-157`, `:234-236` | none needed |
| C1.16 | The `swarm` tool's actions are `message`, `list`, `status`, `stop`, `list_models` | WRONG — the tool advertises **twelve** actions | `crates/jcode-app-core/src/tool/communicate.rs:500-513` | twelve actions listed in `config/skills/swarm-engineering/SKILL.md:553-555` and `README.md:191-195` |
| C1.17 | `swarm list` shows status and activity age; `swarm summary` returns the last ten tool calls | HOLDS | `crates/jcode-app-core/src/tool/communicate.rs:503`, `:505`; `crates/jcode-app-core/src/tool/communicate_tests/input_format.rs:259`, `:311-317`; `crates/jcode-app-core/src/server/comm_sync.rs:199`, `:220` (`limit.unwrap_or(10)`) | none needed |
| C1.18 | `swarm resume` continues a live session | ABSENT — the prompt never said what `resume` does, and it cannot revive a stopped lane | `crates/jcode-app-core/src/server/comm_control.rs:2413` ("Session '{}' has no live agent on the server. Spawn a replacement instead.") | added at `config/skills/swarm-engineering/SKILL.md:608-613` |

## C2 — `config/config.toml`: every key exists in the v1.8.0 schema

jcode ignores unknown keys silently (`Config::load_from_file` deserializes into
the typed struct and drops what it does not know), so a typo in a key is a
setting that never takes effect and never warns. That is why this check is
mechanical rather than a read.

| # | Claim under audit | Verdict | jcode evidence | Fix |
| --- | --- | --- | --- | --- |
| C2.1 | Every key in `config/config.toml` resolves to a field of the matching v1.8.0 config struct | HOLDS | `.swarm/r34-c2-check.py` resolves all 21 sections against the v1.8.0 structs and ends `**NO UNKNOWN KEYS**`, exit 0 | none needed |
| C2.2 | The config file is valid TOML and parses | HOLDS | `tomllib` on the installed copy: 21 sections, `features.auto_poke: True`, `agents.swarm_max_concurrent_agents: 32`, `agents.memory_jev_provider: auto`, `autoreview.enabled: True` | none needed |
| C2.3 | No key jcode v1.8.0 removed | HOLDS | `scripts/install --check` runs `find_removed_config_keys` against the v1.8.0 removed-key list and reports "config/config.toml carries no key jcode v1.8.0 removed" | none needed |

## C3 — `config/prompt-overlay.md`: tools, review surfaces, compaction, ambient

| # | Claim under audit | Verdict | jcode evidence | Fix |
| --- | --- | --- | --- | --- |
| C3.1 | The coordination surfaces are `swarm`, `todo`, `bg`, `memory`, `schedule` | HOLDS | `crates/jcode-app-core/src/tool/mod.rs:520` (`todo`), `:521` (`bg`), `:528` (`memory`), `:539` (`schedule`), `:572` (`swarm`) | none needed |
| C3.2 | One swarm holds at most `agents.swarm_max_concurrent_agents` live workers, default 32, `0` unbounded | WRONG — same defect as C1.12 | `crates/jcode-swarm-core/src/lib.rs:50`; `crates/jcode-app-core/src/server/comm_session.rs:707-729` | corrected at `config/prompt-overlay.md:405-408` |
| C3.3 | jcode verifies independently without spending a worker, and the native review surfaces are commands the *user* types | HOLDS | `crates/jcode-tui/src/tui/app/commands_review.rs:937-948`, `:950-961`; the commands are `RegisteredCommand`s in `crates/jcode-tui/src/tui/app/state_ui_input_helpers.rs`, not tools | none needed |
| C3.4 | The overlay names no DSH-native surface that jcode v1.8.0 lacks | HOLDS | grep of the overlay for `swarm_review`, `swarm_task`, `swarm_graph`, `team_task_*`, `spawn_teammate`, `interrupt_agent`, `job_output`, `job_list`, `job_kill`, `todo_write`, `schedule_update`, `schedule_delete`, `create_goal`, `get_goal`, `update_goal`, `wait_agent`, `list_agents`, `send_message`, `subagent`: **0 matches** | none needed |
| C3.5 | The compaction and ambient claims | HOLDS | the overlay makes no compaction or ambient claim (grep: 0 matches for `compact`, `ambient`, `context window`); the ambient rules live in `config/config.toml:174-186` and are correct | none needed |

## C4 — `config/skills/**`: every jcode-surface claim

The core `swarm-engineering` Skill and the nine `swarm-craft-*` Skills.

| # | Claim under audit | Verdict | jcode evidence | Fix |
| --- | --- | --- | --- | --- |
| C4.1 | A worker runs on the coordinator's model, keeping the coordinator's auth route | WRONG — same defect as C1.3 | `crates/jcode-app-core/src/server/spawn_model_selection.rs:144-175` | corrected at `config/skills/swarm-engineering/SKILL.md:547-551` |
| C4.2 | A worker gets a fresh tool registry | HOLDS, incomplete (no MCP tools) | `crates/jcode-app-core/src/server/headless.rs:72`, `:78-89` | completed at `config/skills/swarm-engineering/SKILL.md:547-549` |
| C4.3 | Effort is pinned by `agents.swarm_effort`, not per call | HOLDS, default missing | `crates/jcode-app-core/src/server/spawn_policy.rs:13-20` | "unset is `low`" added at `config/skills/swarm-engineering/SKILL.md:552-553` |
| C4.4 | The `swarm` tool's real sub-commands are `message`, `list`, `status`, `stop`, `list_models` | WRONG — twelve actions are advertised | `crates/jcode-app-core/src/tool/communicate.rs:500-513` | corrected at `config/skills/swarm-engineering/SKILL.md:553-555` |
| C4.5 | "Jcode v1.8.0 has no board, no task queue and no job list" | WRONG — the registry registers `todo`, `bg`, `schedule` and `memory` | `crates/jcode-app-core/src/tool/mod.rs:520`, `:521`, `:539`, `:528` | corrected at `config/skills/swarm-engineering/SKILL.md:555-557` |
| C4.6 | A worker receives only the todo's `description` field | WRONG — the worker receives the todo's whole lane brief (status, content and details) | `crates/jcode-app-core/src/server/swarm_todo_link.rs:293-314` (`lane_brief`) | corrected at `config/skills/swarm-engineering/SKILL.md:641-646` |
| C4.7 | The todo field is named `description`; `details` is rejected | HOLDS, with the mapping corrected — the *stored* name behind `description` is `details` | `crates/jcode-app-core/src/tool/todo_names.rs:102-115`, `:316-345` | clarified at `config/skills/swarm-engineering/SKILL.md:644-646` |
| C4.8 | The automatic end-of-turn review bails out "in remote mode" | STALE/imprecise wording — it bails out when the app is a wire-connected client, which the product TUI is | `crates/jcode-tui/src/tui/app/commands_review.rs:937-948`; `src/cli/tui_launch.rs:215` | reworded at `config/skills/swarm-engineering/SKILL.md:700-704` |
| C4.9 | `jcode ambient run-visible` builds a local app, so the trigger fires there | HOLDS | `crates/jcode-app-core/src/ambient/runner.rs:915-931`, `:1091` | none needed |
| C4.10 | The nine craft Skills make no jcode-surface claim | HOLDS | grep of `config/skills/swarm-craft-*/SKILL.md` for `jcode`, `v1.8.0`, `~/\.jcode`, tool names: only the shared `~/.jcode/prompt-overlay.md` path in `swarm-craft-shared`, which is correct | none needed |
| C4.11 | The Skills claim no DSH-native surface that jcode lacks | HOLDS | grep of `config/skills/**` for `swarm_review`, `team_task_*`, `job_*`, `todo_write`, `create_goal`, `wait_agent`, `list_agents`, `send_message`, `subagent`, `spawn_teammate`, `interrupt_agent`, `schedule_update`, `schedule_delete`: **0 matches** | none needed |

## C5 — `README.md`: every claim pinned to jcode

All 127 jcode citations in the README were resolved against the v1.8.0 tree
(swept mechanically: 0 missing files, 0 out-of-range line numbers).

| # | Claim under audit | Verdict | jcode evidence | Fix |
| --- | --- | --- | --- | --- |
| C5.1 | The token table (measured on jcode v0.99.1) | STALE — the table measures v0.99.1, and the README says so; but every "current" surface claim drawn from it was re-checked against v1.8.0 | the README labels the table as a v0.99.1 measurement in all 16 places it appears | kept, labelled; the surface claims behind it re-checked (C5.5–C5.9) |
| C5.2 | The tier byte ceilings and the sizes beside them | STALE — the sizes were the pre-compression numbers | measured: 6,049 / 28,258 / 31,514 against ceilings 7,000 / 34,500 / 37,500 | re-measured at `README.md:414-418`, `:453-458` |
| C5.3 | The pointer in the Skill's section 10 costs 444 bytes | STALE — it costs 825 after the section-10 rewrite | measured from the current `config/skills/swarm-engineering/SKILL.md` | corrected at `README.md:713-714` |
| C5.4 | The memory provider auto-order is jcode → OpenRouter → TypeSafe → AI/ML API | WRONG — the code resolves jcode → TypeSafe → OpenRouter → AI/ML API; the architecture note lists OpenRouter before TypeSafe, and the code is the authority | `crates/jcode-base/src/jev/route_resolution.rs:18-43`; `docs/MEMORY_ARCHITECTURE.md:53-59` | corrected at `README.md:211-215`; the doc's differing order is named |
| C5.5 | The `swarm` tool's sub-commands are `message`, `list`, `status`, `stop`, `list_models` | WRONG — twelve actions | `crates/jcode-app-core/src/tool/communicate.rs:500-513`, aliases at `:638-649` | corrected at `README.md:191-201` |
| C5.6 | An override keeps the coordinator's auth route | WRONG — same defect as C1.3 | `crates/jcode-app-core/src/server/spawn_model_selection.rs:144-175` | corrected at `README.md:165-170` |
| C5.7 | `agents.swarm_max_concurrent_agents` — `0` means unbounded | WRONG — same defect as C1.12 | `crates/jcode-swarm-core/src/lib.rs:50` | corrected at `README.md:176-182` |
| C5.8 | "the product TUI is the remote one" / "the product TUI runs remote" | STALE/imprecise wording | `src/cli/tui_launch.rs:215`; `crates/jcode-tui/src/tui/app/mod.rs:2139` | reworded at `README.md:304`, `:967-970`, `:1003-1006` |
| C5.9 | Effort is pinned but its default is unstated | HOLDS, default missing | `crates/jcode-app-core/src/server/spawn_policy.rs:13-20` | "unset effort is `low`" added at `README.md:174-175` |
| C5.10 | `~/.jcode/mcp.json` is the MCP config, "a historical v0.99.1 path, not re-verified against the v1.8.0 tree" | STALE — it *is* verified against v1.8.0 | `crates/jcode-base/src/mcp/protocol.rs:723-731` | re-verified at `README.md:51-53`, `:1229`, `:1259-1262` |
| C5.11 | `~/.jcode/servers.json` is "a historical observation, not re-verified against the v1.8.0 tree" | STALE — it *is* the running-server registry in v1.8.0 | `crates/jcode-base/src/registry.rs:5` | re-verified at `README.md:1245-1246`, `:1257-1262` |
| C5.12 | The v1.8.0-confirmed paths are only the home, `~/AGENTS.md`, the skills root and the config file | STALE — the sessions directory, the global goal directory, the server registry and the global MCP config are confirmed too | `crates/jcode-app-core/src/server/runtime_ssh_sessions.rs:29`; `crates/jcode-base/src/goal.rs:526-527`; `crates/jcode-base/src/registry.rs:5`; `crates/jcode-base/src/mcp/protocol.rs:723-731` | extended at `README.md:1233-1251` |
| C5.13 | The config file is `~/.jcode/config.toml` (`crates/jcode-base/src/config.rs:619`) | WRONG citation — that line is `pub hooks: HooksConfig` | `crates/jcode-base/src/config/config_file.rs:24-27` (`Config::path()`) | citation corrected at `README.md:1241-1242` |
| C5.14 | The global `~/AGENTS.md` is loaded (`crates/jcode-base/src/prompt.rs:407-411`) | HOLDS, wrong line — that is the call site, not the path resolution | `crates/jcode-base/src/prompt.rs:977-980` (`user_home_path("AGENTS.md")`) | citation corrected at `README.md:1237-1238` |
| C5.15 | `~/.local/bin/jcode` is one of the recorded paths | HOLDS, incomplete — it is the Unix launcher path; Windows uses `%LOCALAPPDATA%\jcode\bin` | `crates/jcode-build-support/src/paths.rs:378-404` | qualified at `README.md:1248-1251` |
| C5.16 | The prompt-overlay layer is `~/.jcode/prompt-overlay.md`, "exactly where this repo installs its overlay" | WRONG — `scripts/install` does **not** write that file; it only checks it against the live copy | `scripts/install:27-28`, `:45` (`LIVE_PROMPTS`), `:432`; `crates/jcode-base/src/prompt.rs:418-423` | corrected at `README.md:91-95` |
| C5.17 | The install targets are `~/.jcode/config.toml` and `~/.jcode/skills/*` | HOLDS, incomplete — the targets follow `JCODE_HOME` | `crates/jcode-storage/src/lib.rs:164-171`; `crates/jcode-base/src/config/config_file.rs:24-27` | qualified at `README.md:20-22` |

## C6 — `scripts/install`: it writes where v1.8.0 reads, and the drift is measured

| # | Claim under audit | Verdict | jcode evidence | Fix |
| --- | --- | --- | --- | --- |
| C6.1 | The installer writes to the paths jcode v1.8.0 reads | WRONG — the installer hard-coded `$HOME/.jcode` and ignored `JCODE_HOME`, so under a set `JCODE_HOME` the installed config and skills landed where jcode would not read them | `crates/jcode-storage/src/lib.rs:164-171` (`jcode_dir()` returns `JCODE_HOME` verbatim, else `home/.jcode`); `crates/jcode-base/src/config/config_file.rs:24-27`; `crates/jcode-base/src/skill.rs:290-296` | `scripts/common.sh`, `scripts/install` and `scripts/uninstall` now resolve the jcode home the way jcode does |
| C6.2 | The live `~/.jcode` drift is measured, not guessed | HOLDS | `scripts/install --check` against the default home: "2 passed, 4 failed, 1 warning" — and `Test-Path $env:USERPROFILE\.jcode` is **False**, so this host has no live jcode home at all: those failures are the absence of an install, not drift | the report says so rather than calling it drift |
| C6.3 | The install is correct when a jcode home exists | HOLDS | `.swarm/r34-install-test.sh` installs into a throwaway `JCODE_HOME`, and `scripts/install --check` against it reports "verify: 7 passed, 0 failed, 0 warnings" | none needed |
| C6.4 | The repo's own checks still pass | HOLDS | `bash -n` on all three scripts (exit 0); the 126-row protected-string contract replayed against the current tiers: **0 failing, 0 of which were already failing at HEAD** (0 regressions); the config-schema check: exit 0 | none needed |

## C7 — the v1.8.0 surfaces the shipped prompts never mention

The candidate set, each confirmed against source, and whether the shipped tiers
name it.

| Surface | In the tiers? | jcode evidence |
| --- | --- | --- |
| `/poke` (the pump's on/off switch) | **Mentioned** — `config/swarm-prompt.md:55`, `config/prompt-overlay.md:431` | `crates/jcode-tui/src/tui/app/commands.rs:153-157`, `:234-236`; `crates/jcode-tui/src/tui/app/state_ui_input_helpers.rs:141` |
| The todo follow-up pump | **Mentioned** — `config/swarm-prompt.md:50-55`, `config/prompt-overlay.md:426-431`, `config/config.toml:94-103` | `crates/jcode-todo-policy/src/lib.rs:763-790`; `crates/jcode-todo-policy/src/followup.rs:497-515`; `crates/jcode-app-core/src/server/runtime_ssh_loops.rs:680-700` |
| The ambient mode knobs | **Mentioned** — `config/config.toml:174-186` | `crates/jcode-app-core/src/ambient/runner.rs:915-931`, `:1091` |
| `/loop` (repeat the current task on a timer) | **Not mentioned** | `crates/jcode-tui/src/tui/app/state_ui_input_helpers.rs:158`; `crates/jcode-tui/src/tui/app/timed_loop.rs:14` |
| `/overnight` (a supervised overnight coordinator) | **Not mentioned** | `crates/jcode-tui/src/tui/app/state_ui_input_helpers.rs:159`; `crates/jcode-tui/src/tui/app/remote/key_handling_runtime_commands.rs:83` |
| `load_tools` (the rarely-used-tool loader) | **Not mentioned** | `crates/jcode-app-core/src/tool/load_tools.rs:16` (`LOAD_TOOLS_NAME`), `:25-37` (the rarely-used list), `:51-80` (the deferral), `:98-136` (the tool) |
| On-demand MCP exposure (`tools.mcp_tools`) | **Not mentioned** | `crates/jcode-base/src/config.rs:729-768` (`McpToolsMode`), `:819` (the default is `auto`); `crates/jcode-app-core/src/agent/turn_execution.rs:666-671`, `:775-780`, `:788` |
| The `mcp` management tool (`search`, `call`, `list`, `connect`, …) | **Not mentioned** | `crates/jcode-app-core/src/tool/mcp.rs:180-181` (`mcp_search`), `:341-343` (`mcp_call`), `:600-665` (the `mcp` tool) |
| The MCP config resolution order (`.jcode/mcp.json` → `.mcp.json` → `.claude/mcp.json`; `<jcode home>/mcp.json`) | **Not mentioned** | `crates/jcode-base/src/mcp/protocol.rs:684-693`, `:723-731` |

**Reading of C7.** None of the six unmentioned surfaces is a defect in the
shipped policy. Three of them (`/loop`, `/overnight`, `load_tools`) are
host-side affordances a user drives, not a coordinator's business; the tier
that names user-typed review commands (`config/swarm-prompt.md:18-19`) names
those because the policy has to say *the model cannot run them*. On-demand MCP
exposure and the `mcp` management tool are configuration and MCP-server
concerns: the repo ships `config/mcp.example.json` and points at MCP as the
extension point (`docs/native-capability-map.md:39-40`), and the MCP tool is
model-visible and self-describing. They are listed here so the set is complete
and the next reader does not re-derive it.

---

## What the round changed

One commit carries the fixes, because every one of them is a correction to a
claim about the same jcode release and splitting them would leave the tree in a
state where some claims are right and others are not.

| File | What changed |
| --- | --- |
| `config/swarm-prompt.md` | C1.2, C1.3, C1.5, C1.12 |
| `config/prompt-overlay.md` | C3.2 |
| `config/skills/swarm-engineering/SKILL.md` | C1.6, C1.8, C1.16, C1.18, C4.1–C4.5, C4.8 |
| `README.md` | C5.2–C5.17 |
| `scripts/common.sh`, `scripts/install`, `scripts/uninstall` | C6.1 |
| `docs/native-capability-map.md` | stale `config/config.toml` line citations and the "remote product TUI" wording, corrected against the re-measured config |

## What the round did not cover

- **The jcode source outside `D:\project\jcode` at HEAD `0cc049e7e`.** A claim
  about a jcode build other than that tree is not settled here.
- **`scripts/install`'s own behaviour beyond the checks above.** The historical
  gates (`scripts/test`, `scripts/doc-check`, `scripts/prompt-contract`) live
  only in the file history at commit `39ce723` and cannot run against the
  current tree; the 126-row contract was replayed from there instead, and the
  repo's live checks are `scripts/install --check` and `--dry-run`.
- **The plugin checkout at `D:\project\dsh-plugins\dsh-swarm-workflow`.** Its
  own `docs/native-capability-map.md` citations were re-checked for line
  validity, but that repo's claims are audited by its own round.
