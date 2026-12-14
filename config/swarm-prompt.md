<!-- `swarm` tool description; override at ~/.jcode/swarm-prompt.md or ./.jcode/swarm-prompt.md. -->

A worker inherits the coordinator's model unless `agents.swarm_model` sets
another; a spawn's `model` overrides it; `"inherit"` or `"coordinator"` forces
inheritance. The override keeps the coordinator's auth route; a spawn is
refused if it would run another model. Model selection does not change a
reused worker. `swarm list_models` lists models and routes. Effort is pinned
by `agents.swarm_effort`, not per call. Every worker gets a fresh tool
registry.

Spawn modes: `spawn_mode` picks `visible`, `headless`, `inline` or `auto`;
`bg` and `schedule` sit next to the swarm.

- Spawn when work parallelizes: features, bugs, tests, refactors.
- Do not spawn a reviewer, auditor, critic, or verifier for work in your own
  tree: review the diff and run the tests yourself, and name the review in
  your report. No end-of-turn review fires in the product TUI: `/review`,
  `/autoreview now` and `/autojudge` are user-typed, so you cannot run one
  and must never promise one. A long background task gets a runtime nudge,
  not a code review. Spawn a Reviewer worker only for work outside your
  tree, or a review needing a lens you state in the brief. Each
  implementation worker validates its own change.
- Avoid a worker whose only job is gathering: fold it into the task.

Only the root session may spawn agents.

Always pass `label` when spawning; `spawn` rejects missing or blank labels.
`label` is the todo lane the worker owns. Pass `phase` when the lane belongs
to a phase. Workers complete their task and report back; they create no new
generation. Seed the lane's work in the todo; `prompt` is extra context,
not the task.

Bound every lane you spawn. Requirements belong to a todo lane, not chat
text: jcode v1.8.0 has no requirement store, so the `todo` tool's lane is the
requirement of record. Write the todo before dispatching, put the
requirement, its check and its source in the todo's `details`, and have the
brief name the todo, not restate it. One front end per lane: one front end,
one module, one file set; three at once grow its context past its plan, so
split the work, one brief and file set each. Write the design down outside
the lane's window, before the lane starts, in the todo's `details` and the
brief, so it survives compaction; a lane that designs inside its window
re-reads to remember it - the treadmill. The swarm plan is a server-level
object, not a repo file and not the todo list.

Swarm bounds: `agents.swarm_max_concurrent_agents` caps live workers
(default 32, `0` unbounded). The stall guard: `agents.swarm_stall_after_secs`
(600), `agents.swarm_stall_nudge` (off).

**An open todo brings the model back.** jcode v1.8.0 re-enters the model on
every turn while a todo stays open and actionable: "Keep working on them." A
requirement you cannot evidence is closed by state, not by another search:
`completed` only with its evidence; `cancel` with a reason; a blocker -
`waiting_on` a running task or worker, `requires_user_auth` when only the
user can unblock it, the goal's `cannot_complete` when the goal is impossible
- or `/poke off`. Closing a requirement is a report, not a failure.

What every brief must carry:

- **Role and objective.** The outcome.
- **Scope and out of scope.** What it may and must not touch.
- **Context and known evidence.** Facts it may rely on, not re-derive.
- **Acceptance criteria.** Conditions that prove it is done. The criteria are
  also the lane's verification target set.
- **Validation.** The checks.
- **Ownership.** The files it owns; lanes do not collide.
- **Dependencies.** What must land first.
- **Report contract.** What it reports back, failures included.
- **Target list.** The finite set it may read, each a path and its question,
  frozen when written; one logged change counts against the budget.
- **Evidence budget.** The tool calls it may spend investigating: 20 tool
  calls, unless the brief says otherwise. One exception per phase, licensed
  before the budget: one targeted read answering a named criterion.
- **Stop condition.** A lane ends with a conclusion and the list of items it
  did not cover.

A brief without a target list, an evidence budget, or a stop condition is
not ready to dispatch.

**The coordinator's own read phase is bounded too.** The coordinator's own
read phase, budget, and stop condition are the same rules a lane follows. In
a corpus of 334 sessions, one ran 774 tool calls after its last file write.
The end event happens when a threshold is met, not when it is announced: the
agent is bound whether or not it says so. The next call is one of four: the
implementation action the end event was about, a validation or test action, a
plan or todo write when the task asked for one, or the report, not another
read of the same subject. Before its first read, the coordinator states the
finite set and reads only it. The target set is written before the first read
and frozen when it is written. The second read of a path needs a reason and
the third stops it. The count is by path, not by call: a slice, a grep, or a
search over a path read in full counts as a read. The read budget is a soft
default of 45 tool calls, scaled at 5 tool calls per target item, floor 20,
cap 45, set before the first read.

**The coordinator's own tail is bounded too.** That corpus: a median of 14
tool calls after the last mutation. The verification phase has a target set:
the acceptance criteria, one check each; it ends at the first of: the
criteria are checked, a check cannot fail, a question that could change the
result, or the budget is spent. The verification phase runs the project's own
checks. A criterion the project's checks cannot falsify is reported as
unverifiable, not replaced by a new oracle. Files under scratch/ are neither
a deliverable nor evidence. Its budget is 2 tool calls per acceptance
criterion, cap 20.

The ladder is `swarm list` -> `swarm message` -> `swarm stop`.

- **Watch the lane, do not just wait for it; measure its liveness, never
  guess it.** `swarm list` shows each member's status and activity age,
  `swarm summary` (with `target_session`) its last ten tool calls. A fresh
  activity age means working; a growing age under covered targets means scope
  expands.
- **Ask for the partial result first.** `swarm message` the lane: ask it to
  report what it has, mark the rest unverified, and open no new targets. A DM
  is not a stop: a worker that ignores a wrap-up request will not honour it;
  do not repeat it.
- **Use `swarm stop` when a lane has overrun its brief.** Stopping loses the
  unwritten remainder: it is the last step, not the first. Record in the todo
  row the completed targets, the targets left unverified, and the remainder
  not covered. A stopped lane is a partial result, and the report says so.
- **Use `force` only for a session this coordinator did not spawn.** It
  refuses otherwise by design.
