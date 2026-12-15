# Native capability map: the DSH swarm workflow on jcode v1.8.0

This document is a reference for readers of this repository who already know the
DeepSeek Harness plugin `dsh-swarm-workflow` and want to know what carries each
of its jobs once the prompt set runs on **jcode v1.8.0** instead. It compares two
things and nothing else: the DSH plugin at
`D:\project\dsh-plugins\dsh-swarm-workflow`, and the jcode v1.8.0 agent as this
repository configures it (`config/config.toml`, `config/prompt-overlay.md`,
`config/swarm-prompt.md`, `config/skills/`). Every row names the DSH surface as
the DSH plugin names it, names the jcode v1.8.0 mechanism that carries the same
job, and says what changed.

How to read the evidence: a jcode-side claim is cited as `path:line` in the jcode
source at `D:\project\jcode`; a DSH-side claim is cited in the plugin checkout.
"Absent in jcode v1.8.0" is a claim about the v1.8.0 tool registry
(`crates/jcode-app-core/src/tool/mod.rs`) and is backed by the registry lines
that show what is and is not registered. No number in this document is a
measurement; the counts that appear are counts read off a cited list.
DSH-side citations are given as ranges wide enough to contain the quoted
content, because the plugin checkout is edited as the port proceeds.

## Capability table

| DSH surface (`dsh-swarm-workflow`) | jcode v1.8.0 mechanism | Note |
| --- | --- | --- |
| Delegation: `subagent`, `subagent_fork`, `workflow`, `spawn_teammate` (`swarm-prompt.md:18-23`) | The `swarm` tool, `action: "spawn"` — registered at `crates/jcode-app-core/src/tool/mod.rs:572`; the advertised action set at `crates/jcode-app-core/src/tool/communicate.rs:500-513`; the spawn handler at `crates/jcode-app-core/src/tool/communicate.rs:1234-1245` | One tool and one spawn action, not four delegation surfaces. There is no jcode v1.8.0 fork-a-conversation action and no scripted fan-out action. Spawn mode is a config value here (`config/config.toml:151`, `swarm_spawn_mode = "inline"`), and the concurrency ceiling is `config/config.toml:162`. |
| Model routing for a worker: `list_subagent_models`, plus `provider`, `model` and `reasoning_effort` on the delegation call (`swarm-prompt.md:4-9`) | The `swarm` tool's `list_models` action (`crates/jcode-app-core/src/tool/communicate.rs:511`, and the catalogue it renders at `:421-422`) and the `model` field on the spawn input (`crates/jcode-app-core/src/tool/communicate_schema_tests.rs:289-299`) | The catalogue is an action on the same tool, not a separate listing surface. A running worker keeps the model it was started with. |
| Messaging a running lane: `send_message` (`swarm-prompt.md:115-118`) | The `swarm` tool's `message` action (`crates/jcode-app-core/src/tool/communicate.rs:502`, handler at `:860`) | One message action covers both the plain message and its DM variant: the action name is normalized at `crates/jcode-app-core/src/tool/communicate.rs:638`. |
| Waiting for a worker: `wait_agent` (`prompt-overlay.md:67-77`) | The `swarm` tool's `await_members` action (`crates/jcode-app-core/src/tool/communicate.rs:507`) | The wait is a swarm action, not a separate agent-status tool. |
| Stopping or steering a lane: `swarm_child` with `action: "steer"` / `action: "stop"`, and `interrupt_agent` (`swarm-prompt.md:115-127`) | The `swarm` tool's `stop` action (`crates/jcode-app-core/src/tool/communicate.rs:508`, handler at `:1329`, which requires a `target_session`) | jcode v1.8.0 advertises `stop` but no steer action; a running lane is redirected by sending it a `message`. |
| Shared task board: `team_task_create`, `team_task_get`, `team_task_list`, `team_task_update`, read through `swarm_task` (`prompt-overlay.md:74-76`, `swarm-prompt.md:30-42`) | **Absent in jcode v1.8.0.** The tool registry registers no board tool (`crates/jcode-app-core/src/tool/mod.rs:457-546`) and the swarm tool's advertised actions contain none (`crates/jcode-app-core/src/tool/communicate.rs:500-513`). The job is carried by the `todo` tool (`crates/jcode-app-core/src/tool/mod.rs:520`): every spawned worker owns one lane in the coordinator's todo (`crates/jcode-app-core/src/tool/communicate.rs:1236-1245`) | The requirement of record becomes the brief plus the todo lane, and its durable copy is a file in the workspace of the work item, not a board row. |
| Round ledger: `todo_write` (`swarm-prompt.md:25-28`, `swarm-prompt.md:44-64`, `prompt-overlay.md:71-73`) | The `todo` tool (`crates/jcode-app-core/src/tool/mod.rs:520`) | One todo list carries the ledger. jcode's todo list also pumps the session: while an item stays open, the session ends the turn and starts the next one itself (`config/config.toml:94-103`, which cites `jcode-tui/src/tui/app/input.rs:1487-1525` and `jcode-todo-policy/src/lib.rs:763-777`), so an item has to be closed with its evidence. |
| Session goal: `create_goal`, `get_goal`, `update_goal` (`swarm-prompt.md:92-96`, `prompt-overlay.md:67-77`) | **Absent in jcode v1.8.0.** No goal tool is registered (`crates/jcode-app-core/src/tool/mod.rs:457-546`) and no goal action is advertised (`crates/jcode-app-core/src/tool/communicate.rs:500-513`). The job is carried by the `todo` list (`crates/jcode-app-core/src/tool/mod.rs:520`) and by the closing rule the prompt tiers teach | There is no goal object to open, read back or close; the "close the goal" discipline moves into the todo's closing states. |
| Worker roster and liveness: `list_agents` (`swarm-prompt.md:100-104`) | The `swarm` tool's `list` and `status` actions (`crates/jcode-app-core/src/tool/communicate.rs:503`, `:505`, handler at `:1386`) | Roster and status come from one tool. The member rendering carries activity age (`crates/jcode-app-core/src/tool/communicate_tests/input_format.rs:259`, `:311-317`). |
| Background job list: `job_list`, `job_output`, `job_kill` (`prompt-overlay.md:67-77`) | The `bg` tool (`crates/jcode-app-core/src/tool/mod.rs:521`) | The registry registers one background surface and no separate list, output or cancel tool (`crates/jcode-app-core/src/tool/mod.rs:457-546`); background work is a jcode background task, not a host-side job list. |
| Scheduled follow-up: `schedule_create`, `schedule_edit`, `schedule_view`, `schedule_list` (host scheduling surfaces; the plugin's prompt set does not name them) | The `schedule` tool (`crates/jcode-app-core/src/tool/mod.rs:539`, `ambient::ScheduleTool`) | One scheduling tool, and this repository enables the ambient machinery around it (`config/config.toml:92`, `:174-186`). The registry registers no second scheduling surface (`crates/jcode-app-core/src/tool/mod.rs:457-546`). |
| Lane activity instrument: `tools/lane/activity.mjs`, run as `node tools/lane/activity.mjs --lane <substring>` (`swarm-prompt.md:105-114`) | **No equivalent instrument in jcode v1.8.0.** The registry registers no analyzer (`crates/jcode-app-core/src/tool/mod.rs:457-546`). What jcode offers instead is member status and activity age from the swarm tool (`crates/jcode-app-core/src/tool/communicate.rs:503`, `:505`; `crates/jcode-app-core/src/tool/communicate_tests/input_format.rs:259`, `:290`, `:311-317`) | Dropped in full; see "Deliberately dropped" below. |
| Craft guidance and its injection: `craft/craft-map.json`, `craft/inject.mjs`, `craft/craft-notice.md` (`README.md:481-487`, `README.md:696`), and the `swarm-craft-*` skills (`README.md:43-50`, `README.md:59`) | Skills: a directory holding a file named exactly `SKILL.md`, discovered by the skill registry (`crates/jcode-base/src/skill.rs:483-489`, `:492-510`) and activated on demand; the active skill prompt is a dynamic prompt layer (`docs/SYSTEM_PROMPT_CONFIG.md:17`) | The skills survive as jcode Skills in this repository (`config/skills/swarm-craft-*/SKILL.md`); the automatic injection does not. See "Deliberately dropped" below. |
| Compiler tooling: the TypeScript, Python, Java and Go front ends under `tools/lsp/` (`README.md:359-363`) | **No native equivalent in jcode v1.8.0.** The registry registers no language-server or compiler tool (`crates/jcode-app-core/src/tool/mod.rs:457-546`), and the swarm tool adds none (`crates/jcode-app-core/src/tool/mod.rs:572`). The answer is **MCP, not a port of that tooling** (`docs/MCP_REMOTE.md:21-45`) | jcode reaches compiler-grade capability by connecting an MCP server; the compiler arm itself is not reimplemented here. |
| MCP server configuration (host-level; the DSH plugin ships no MCP configuration of its own) | MCP servers declared in `~/.jcode/mcp.json` or a project `.mcp.json` (`docs/MCP_REMOTE.md:21-45`); the model reaches them with `mcp action=search` and `mcp action=call` (`docs/MCP_REMOTE.md:16-19`); MCP tools are registered into the same registry (`crates/jcode-app-core/src/tool/mod.rs:1265`, `:1344`) | This repository ships the example at `config/mcp.example.json:1-22` and no live server configuration, so MCP is the extension point the map points at, not a running dependency. |
| Review surfaces: the verdict record named `swarm_review` (`prompt-overlay.md:384`) and the two independent-verification paths of policy section 12.4 (`prompt-overlay.md:393-407`) | The `[autoreview]` and `[autojudge]` session features — both enabled in this repository (`config/config.toml:232-257`) — and the `selfdev` tool (`crates/jcode-app-core/src/tool/mod.rs:540`) | jcode's reviewer inspects the repository's actual changes and reports findings; it is an end-of-turn judge over the diff, not a verdict stored on a shared board. The registry registers no verdict-record surface (`crates/jcode-app-core/src/tool/mod.rs:457-546`). In v1.8.0 the automatic end-of-turn trigger returns early in the product TUI, which is a wire-connected client, and the on-demand command still launches one (`config/config.toml:238-245`, `:253-255`). |
| Prompt layers and policy injection: the plugin's `prompt-overlay.md` (the Global Execution Policy and section 12, `prompt-overlay.md:348-355`) and its `swarm-prompt.md` (the delegation briefing, `swarm-prompt.md:1-2`) | The seven-layer prompt stack (`docs/SYSTEM_PROMPT_CONFIG.md:6-17`): base prompt, capability modules, self-dev guidance, `AGENTS.md` (layer 4), the project and global prompt overlay (layer 5: `./.jcode/prompt-overlay.md` and `~/.jcode/prompt-overlay.md`), preferred tools (layer 6), and memory plus the active skill prompt (layer 7). The swarm tool description carries `.jcode/swarm-prompt.md` (`docs/SYSTEM_PROMPT_CONFIG.md:51-54`; `crates/jcode-app-core/src/tool/mod.rs:567-572`) | Same three tiers, different carrier: this repository ships `config/swarm-prompt.md`, `config/prompt-overlay.md` and `config/skills/swarm-engineering/SKILL.md`. |
| The brief contract: the fields every brief must carry (`swarm-prompt.md:44-66`) | The spawn input itself — `label`, `prompt`, `model`, `spawn_mode` and the todo stage the worker joins (`crates/jcode-app-core/src/tool/communicate.rs:583`, `:592-600`, schema at `:670-712`) | There is no brief schema to validate against; the brief is the prompt string, and the label is the name the roster shows. |

## Deliberately dropped

### 1. Automatic craft injection

The DSH plugin injects craft guidance into a lane without the lane asking for
it. The bundle carries `craft/craft-map.json` (the mapping table: a request names
a language and a topic, and the table says which section answers it),
`craft/inject.mjs` (the decision: read the request, choose the sections, cut
them out of the shipped files, build the message) and `craft/craft-notice.md`
(the passage the prompt carries) — `README.md:481-487`, `README.md:696`. The plugin's own
method skill states the result: "The craft reaches the lanes by path, by name,
and with the request" (`README.md:469-479`), and the craft arrives with the
request (`README.md:481-487`).

jcode v1.8.0 has no such stage. Its Skills are directories holding a file named
exactly `SKILL.md` (`crates/jcode-base/src/skill.rs:483-489`, `:492-510`), they
are activated on demand, and the prompt stack carries the active skill prompt as
one dynamic layer (`docs/SYSTEM_PROMPT_CONFIG.md:17`). The DSH plugin's own
skill file already describes the craft skills this way — "The craft Skills are
separate and load on demand" (`skills/swarm-engineering/swarm-engineering.md:593-597`).

**Dropped here:** the mapping table and the injector are not ported, because
jcode v1.8.0 offers no hook that decides per turn which craft sections a
request earns. What this repository ships instead is the craft guidance as
jcode Skills under `config/skills/swarm-craft-*/SKILL.md` — the same nine
`swarm-craft-*` skills the DSH bundle registers (`README.md:45-48`, `:59`) — and
a lane loads the one for its role and its language when it needs it. The craft
reaches the lane by request, never by injection.

### 2. The lane activity parser

The DSH plugin ships `tools/lane/activity.mjs`, which reads the host's session
store and decides a verdict per turn: `thrashing` when a turn made five or more
reads and either compacted or read one path three times and edited nothing,
`working` when the turn edited something, `reading` when it read and edited
nothing, and `idle` when the lane has been silent past the threshold
(`tools/lane/activity.mjs:474-490`, `:507-517`). It also reports the reads per
path, the edits, the compactions and the distance from the last edit
(`tools/lane/activity.mjs:34-44`, `:448-457`), and it is the instrument the
delegation briefing tells the coordinator to reach for before stopping a lane
(`swarm-prompt.md:105-114`).

jcode v1.8.0 has no equivalent instrument. The tool registry registers no
analyzer (`crates/jcode-app-core/src/tool/mod.rs:457-546`). What jcode exposes
instead is the swarm member's status and activity age: the `status` and `list`
actions (`crates/jcode-app-core/src/tool/communicate.rs:503`, `:505`, handler at
`:1386`) render the member's last observed activity, and the swarm tool's own
tests pin both the `last_activity_age_secs` field and a "STALLED (no activity
for …)" notice in that rendering
(`crates/jcode-app-core/src/tool/communicate_tests/input_format.rs:259`, `:290`,
`:311-317`).

**Dropped here:** status and activity age replace the instrument, but the
per-turn verdict — the `working` / `reading` / `thrashing` / `idle`
classification, the reads per path, the compaction count and the distance from
the last edit — has no jcode v1.8.0 carrier and is not reimplemented. The
port of it would be a second parser over a session store jcode does not expose
the way the DSH host does, so this repository leaves the gap open and states it.

## What this map does not cover

- The DSH plugin's `swarm-prompt.md` and `prompt-overlay.md` carry policy
  prose that this repository ported rather than re-implemented; the map names
  the carrier, not the prose.
- The `tools/lsp/` compiler arm is not examined arm by arm; only the fact that
  jcode v1.8.0 has no native counterpart and that MCP is the answer is in
  scope here.
- jcode's own feature flags — `[autoreview]`, `[autojudge]`, `[ambient]` — are
  described only where they carry a DSH job; their full behaviour is documented
  in the jcode source, not here.
