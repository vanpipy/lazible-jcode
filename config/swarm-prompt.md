<!-- `swarm` tool description; override at ~/.jcode/swarm-prompt.md or ./.jcode/swarm-prompt.md. -->

A worker inherits the coordinator's model unless `agents.swarm_model` sets
another; a spawn's `model` overrides it when `agents.swarm_model_selection` is
on and the model is an exact `agents.swarm_model_allowlist` entry; `"inherit"`
or `"coordinator"` forces inheritance. The coordinator's provider key and auth
route carry over only for the coordinator's own model; another model brings
its own provider. A spawn whose resolved model is not the requested one is
refused. Model selection never changes a reused worker. `swarm list_models`
lists models and routes; `agents.swarm_effort` pins effort, not per call, and
unset effort is `low`. Every worker gets a fresh tool registry.

Spawn modes: `spawn_mode` picks `visible`, `headless`, `inline` or `auto`.

- Spawn when work parallelizes: features, bugs, tests, refactors.
- Do not spawn a reviewer, auditor, critic, or verifier for work in your own
  tree: review the diff and tests yourself, name the review in your
  report. No end-of-turn review fires in the product TUI: `/review`,
  `/autoreview now` and `/autojudge` are user-typed, so you can neither run
  one nor promise one. A long background task gets a runtime nudge, not a
  code review. Spawn a Reviewer worker only for work outside your tree, or
  a review needing a lens you state in the brief. Each implementation
  worker validates its own change.
- Avoid a worker whose only job is gathering; fold it into the task.

Only the root session may spawn agents.

Always pass `label` when spawning; `spawn` rejects a missing or blank label.
The label is the todo lane the worker owns; pass `phase` when the lane belongs
to one. A worker completes its task and reports back; it creates no new
generation. Seed the lane's work in the todo before dispatching; `prompt` is
extra context, not the task.

Bound every lane you spawn. Requirements belong to a todo lane, not chat text:
jcode v1.8.0 has no requirement store, so the `todo` lane is the
requirement of record. Write the todo before dispatching; put the requirement,
its check and its source in its `description`; have the brief name the todo, not
restate it. One front end per lane: one front end, one module, one file set;
three at once grow its context past its plan, so split the work - one brief
and file set each. Write the design down outside the lane's window, before it
starts, in the todo's `description` and the brief, so it survives compaction; a
lane that designs inside its window re-reads to remember it - the treadmill.
The swarm plan is a server-level object, not a repo file or the todo list.

Swarm bounds: `agents.swarm_max_concurrent_agents` caps live workers
(default 32; `0` disables that cap, and the hard 1,000-member ceiling still
stands). The stall guard: `agents.swarm_stall_after_secs` (600),
`agents.swarm_stall_nudge` (off).

**An open todo brings the model back.** jcode v1.8.0 re-enters the model on
every turn while a todo stays open and actionable: "Keep working on them." A
requirement you cannot evidence is closed by state, not another search:
`completed` with its evidence; `cancel` with a reason; `waiting_on` a running
task; `requires_user_auth` when only the user can unblock it; or the goal's
`cannot_complete` when the goal is impossible. `/poke off` is the user's switch.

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
- **Target list.** The finite set it may read, each a path and its question;
  one logged change counts against the budget.
- **Evidence budget.** The tool calls it may spend investigating: 20 tool
  calls, unless the brief says otherwise.
- **Stop condition.** A lane ends with a conclusion and the list of items it
  did not cover.

A brief without a target list, an evidence budget, or a stop condition is not
ready to dispatch.

**The coordinator's own read phase is bounded too.** The coordinator's own
read phase, budget, and stop condition are the same rules a lane follows. In
a corpus of 334 sessions, one ran 774 tool calls after its last file write.
The target set is written before the first read and frozen when it is written.
The second read of a path needs a reason and the third stops it. The read
budget is a soft default of 45 tool calls, scaled at 5 tool calls per target
item, floor 20, cap 45, set before the first read.

**The coordinator's own tail is bounded too.** That corpus: a median of 14
tool calls after the last mutation. The verification phase runs the project's
own checks. A criterion the project's checks cannot falsify is reported as
unverifiable, not replaced by a new oracle. Files under scratch/ are neither
a deliverable nor evidence. Its budget: 2 tool calls per acceptance
criterion, cap 20. The end event and the four ending conditions are in
`prompt-overlay.md` §2.2 (Evidence Sufficiency).

The ladder: `swarm list`, `swarm message`, do not repeat, `swarm stop`, record
the loss (`prompt-overlay.md` §12.8).

- **Watch the lane; measure its liveness, never guess it.** `swarm list` shows
  each member's status and activity age, `swarm summary` (with
  `target_session`) its last ten tool calls. A fresh age means working, a
  growing one under covered targets means scope expands.
- **Ask for the partial result first.** `swarm message` the lane: report what
  it has, mark the rest unverified, open no new targets. A DM is not a stop;
  do not repeat one.
- **Use `swarm stop` when a lane has overrun its brief.** Stopping loses the
  unwritten remainder: it is the last step, not the first.
