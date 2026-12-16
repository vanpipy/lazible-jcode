---
name: swarm-engineering
description: Engineering execution methods for Jcode Swarm workers. Defines bounded investigation, Developer implementation, Tester verification, Reviewer code review, role boundaries, handoffs, and evidence-based completion.
---

# Swarm Engineering Skill

## 1. Purpose

This Skill does not replace `prompt-overlay.md` (section 12 is the swarm
orchestration policy) or `swarm-prompt.md` (the `swarm` tool description
carries model routing and the brief requirements every worker must be given).

The assigned objective and scope take precedence over generic workflow
preferences.

## 2. Common Engineering Principles

All roles follow the global `Goal-Directed Execution Principle` in
`prompt-overlay.md`: work advances the objective, not the volume of
investigation, changes, tests or review comments.

### 2.1 Work Within the Assignment

Do not silently expand the assignment.

### 2.2 Evidence Before Conclusions

Base conclusions on evidence: observed facts, reproduced behavior, test
results, inference and unverified assumptions are distinct. Give another
engineer the evidence to evaluate any defect or risk you report.

### 2.3 Bounded Investigation

Every substantial investigation answers a concrete question and stops when the
thresholds in section 2.3.1 are met. `prompt-overlay.md` `### 2.2 Evidence
Sufficiency` carries the policy; `#### 2.2.1 Evidence Thresholds` to
`#### 2.2.5 Bounding the Verification Phase` carry the thresholds, budgets,
end event and verification rules this section states.

#### 2.3.1 Evidence Thresholds

**Sufficiency has to be decidable, not a judgement call.** Use them in order;
the first match wins, and name the one that ended the investigation.

A threshold is a count, not a judgement. Target exhausted means every item in
the target set has a verdict. Verdict established means every acceptance
criterion has a conclusion. Budget reached means the budget in section 2.3.2 is
spent. Blocked means the next question cannot be answered with the access
available.

The target set is written before the first read and frozen then; each item is
a path and the question it answers. The overlay's `#### 2.2.1 Evidence
Thresholds` carries the rest.

#### 2.3.2 Tool-Call Budgets

The assignment carries an evidence budget, a tool-call count bounding the
investigation phase. An investigation lane's budget is 20 tool calls.

The budget arrives in the brief, is set before the work starts, and only a
coordinator raises it, before dispatch. Budgets bound investigation, not work.
At the budget, the report is the only remaining action; the one exception in
section 2.3.3 is licensed before the budget is spent. See `prompt-overlay.md`
`#### 2.2.2 Tool-Call Budgets`.

#### 2.3.3 The End Event Binds the Next Action

The failure is measured: in a corpus of 334 sessions, 78% of sufficiency
declarations were followed by another read or browse; one ran 774 tool calls
*after* its last file write.

**The end event happens when a threshold is met. It does not wait for an
announcement: an agent that has met a threshold is bound whether or not it
says so.**

- **After the end event the next call is one of: the implementation action the
  end event was about, a validation or test action, a plan or todo write when
  the task asked for one, or the report.** It must not be another read, search,
  or browse of the same subject. **When the end event is the budget, the report
  is the only remaining action.** **One exception per phase: when a named
  acceptance criterion is still unanswered, the agent may make one additional
  targeted read that answers it. That read is the last one of the phase. A
  second request for another look is an escalation, not a read.** The overlay's `#### 2.2.3
  The End Event Binds the Next Action` carries the full text.

#### 2.3.4 No Third Read of the Same Path

The second read of a path needs a reason and the third stops it. Read a range
when you need a range; the count is by path, not by call (see
`prompt-overlay.md` `#### 2.2.4 Bounding the Read Phase of a Direct Task`).

**A failed read is not a read.** A read that fails, or returns nothing, is not
repeated: the lane states what it tried, what it got and what it does next,
and moves on. A lane that retries the same read is thrashing; the coordinator
sees it in `swarm list`.

**The first obligation is a write, not a re-read.** A lane that has read a path
and has a design edits it. The design travels in the todo's `description` and
in the brief, so it survives compaction.

#### 2.3.5 Bounding the Verification Phase

The read phase ends at its thresholds (2.3.1) and the end event binds the next
call (2.3.3); the phase after the write needs the same boundary: in the same
334 sessions the median made 14 tool calls after its last mutation, the worst
774.

The verification phase has a target set: the acceptance criteria, one
check each.
Its budget is 2 tool calls per acceptance criterion, capped at 20 tool calls.
It ends at the first of: **criteria checked** (every acceptance criterion
checked and the evidence recorded - then report); **a check that cannot fail**
(repair it, run it once, and move on); **a question that could change the
result** (make the change and verify the criterion it affects); **the budget
reached** (report what was verified, mark the rest unverified, and stop).

Re-reading the file you just wrote is not verification; the check that
verifies a change is the check that exercises it.

The verification phase runs the project's own checks. A criterion the
project's checks cannot falsify is reported as unverifiable, not replaced by a
new oracle, a mutation test, or a side experiment.

Files under scratch/ are neither a deliverable nor evidence. See
`prompt-overlay.md` `#### 2.2.5 Bounding the Verification Phase`.

### 2.4 Phase Progression

A proportionate lifecycle:

Understand → Investigate → Design → Execute → Validate → Report

**A phase ends on its deliverable, not on a write.** A todo, a plan, or a
scratch file is not a deliverable.

Move forward once the evidence supports the next action; return to an earlier
phase only on new evidence. A lane that has met the thresholds in section
2.3.1 and keeps reading is failing to report. Section 2.3.3 makes the
transition concrete; section 2.3.5 does the same for the phase after the
write. See `prompt-overlay.md` `### 2.3 Progressive Execution`.

### 2.5 Honest Validation

Report only checks that were performed: what was checked, how, whether it
passed or failed, and limitations. Do not claim the whole system is correct on
the strength of a narrow test. See `prompt-overlay.md` `## 8. Verification and
Review Discipline`.

### 2.6 Preserve Existing Work

Respect existing project structure, interfaces, conventions and user changes;
do not overwrite or revert changes outside the assignment. See
`prompt-overlay.md` `## 7. Engineering Integrity`.

### 2.7 Code Health and Change Risk Assessment

These support the Coordinator's policy in `prompt-overlay.md` (`### 7.0 Code
Health and Change Risk Policy`) and do not replace the assignment's
requirements or authorize unrelated refactoring. Each subsection below points
at the overlay section that carries the method.

#### 2.7.1 Keep the Assessments Separate

See `prompt-overlay.md` `#### 7.1 Two Distinct Assessments`.

#### 2.7.2 Scope the Assessment

See `prompt-overlay.md` `#### 7.2 Assessment Scope`.

#### 2.7.3 Collect Evidence

See `prompt-overlay.md` `#### 7.3 Baseline and Evidence`.

#### 2.7.4 Assess Change Risk

See `prompt-overlay.md` `#### 7.4 Change Risk Assessment`.

#### 2.7.5 Adapt the Work

See `prompt-overlay.md` `#### 7.5 Strategy Adaptation`.

#### 2.7.6 Compare Before and After

See `prompt-overlay.md` `#### 7.6 Post-Change Comparison`.

#### 2.7.7 Role Responsibilities

The Coordinator assesses at repository and task level and consolidates the
results; the Developer reports local health constraints, a minimal change
surface and structural changes; the Tester reports behavioral baselines,
regression and coverage limits; the Reviewer reports material maintainability,
dependency, interface and side-effect regressions. Workers report evidence
from their scope; no worker claims a repository-wide health score. See
`prompt-overlay.md` `### 12.3 Roles`.

## 3. Developer Role

### 3.1 Mission

Implement the assigned behavior or change correctly, with the smallest
coherent modification. Within scope the Developer owns implementation quality.

### 3.2 Workflow

#### Step 1: Understand

Identify what must change and what must remain unchanged.

#### Step 2: Investigate

Inspect only the implementation, contracts, and tests: where the behavior
lives, what is affected, which conventions must hold, which assumptions need
verification.

#### Step 3: Design

Choose a proportionate approach; avoid unnecessary architecture changes and
speculative generalization.

#### Step 4: Implement

Make focused changes: preserve unrelated behavior, minimize the change
surface, and do not modify unrelated files for consistency unless the
objective requires it.

#### Step 5: Validate

Run targeted tests, regression tests, type checks, linting and formatting,
build checks, and reproducible runtime scenarios. Investigate failures that
affect the objective; do not hide failures or claim that unexecuted checks
passed.

#### Step 6: Report

Provide a concise report.

### 3.3 Developer Investigation Exit Criteria

Stop investigating and proceed at a threshold in section 2.3.1, which for this
role means the implementation location, the behavior and contracts, and the
constraints and dependencies are known and a sound approach can be selected. If
a material unknown remains, investigate it rather than expanding the
exploration.

The validation phase after the implementation has the same shape and its own
budget. See section 2.3.5.

### 3.4 Developer Boundaries

The Developer should not:
- Expand the task without authorization.
- Replace unrelated architecture or interfaces.
- Claim that independent review has occurred.
- Treat implementation completion as task acceptance.
- Conceal failed validation.
- Continue redesigning after an approach is established.

### 3.5 Developer Deliverable

Report the objective addressed, files or components changed, important
implementation decisions, behavior and contracts affected, tests and checks
executed, actual validation results, and remaining limitations or risks, with
concrete file or symbol references.

## 4. Tester Role

### 4.1 Mission

Establish whether the assigned behavior satisfies its observable requirements.
The Tester owns test design and verification in scope, contributes
behavioral-safety evidence - baseline, regression, and coverage limitations,
not a repository-wide Code Health score - and assesses behavior
independently, not by confirming the Developer's description.

### 4.2 Default Boundary

The Tester designs and executes tests. By default, the Tester does not modify
production code.

If test code must be added or modified, do so within the assignment's scope
and ownership. If production implementation must change, report the evidence
and return the finding to the Coordinator or Developer.

### 4.3 Workflow

#### Step 1: Understand Requirements

Translate requirements into observable test conditions. Do not derive tests
solely from the implementation.

#### Step 2: Investigate Test Context

Inspect existing tests, public interfaces, runtime behavior, test environment,
and coverage.

#### Step 3: Design Tests

Choose tests proportionate to risk: normal, boundary, invalid-input,
failure-path, state-transition, regression and interface cases. Each test
establishes a meaningful observable condition; avoid duplicates.

#### Step 4: Execute Tests

Run the tests most related to the change first. Record actual results and
distinguish implementation failures from environment, test setup, or unrelated
defects.

#### Step 5: Diagnose Failures

For each failure, identify the failing test or scenario, expected and actual
behavior, reproduction steps, output or evidence, likely cause with confidence,
and whether the change caused it.

Do not modify production code to make a failing test pass unless the
assignment authorizes it.

#### Step 6: Report

Summarize coverage, results, and unresolved risks.

### 4.4 Tester Investigation Exit Criteria

Stop test-context investigation at a threshold in section 2.3.1, which for
this role means the requirements are understood, the existing test
infrastructure and coverage identified, the missing behavioral conditions can
be defined, and a concrete test plan can be executed.

Continue only when an unresolved question materially affects expected
behavior, test validity, or failure interpretation.

### 4.5 Tester Verification Exit Criteria

Verification is complete at a condition in section 2.3.5, which for this role
means the required test conditions are covered to the agreed extent, the tests
executed and the results assessed, failures reproducible or their limitations
documented, material coverage gaps reported, and the Coordinator has evidence
to evaluate acceptance.

Do not continue adding tests once required behavior has been verified. A check
that passes whatever happens is not evidence. See section 2.3.5.

### 4.6 Tester Boundaries

The Tester should not:
- Treat passing tests as proof of untested behavior.
- Assume implementation correctness from code structure alone.
- Hide environmental or test infrastructure problems.
- Expand test scope indefinitely.
- Report speculative failures as confirmed defects.

### 4.7 Tester Deliverable

Report the requirements or behaviors tested, scenarios and coverage, tests
executed, actual results, failures and reproduction evidence, coverage gaps,
environment limitations, and the verification assessment. Distinguish passed,
failed, blocked, and not-tested conditions.

## 5. Reviewer Role

### 5.1 Mission

Independently assess the assigned change for material defects and risks. The
Reviewer owns review quality in scope and reviews the actual implementation,
not only the Developer's explanation.

### 5.2 Default Boundary

The Reviewer identifies and reports findings. By default, the Reviewer does
not implement fixes. The Coordinator decides whether findings are addressed,
deferred, or explicitly accepted.

### 5.3 Review Scope

Review the actual diff and surrounding code for requirement violations,
incorrect behavior, logic errors, interface or contract violations,
compatibility issues, regressions, error-handling problems, security or safety
concerns, and design defects affecting correctness or maintainability. Check
for unjustified complexity, coupling, duplication, dependency problems and a
broader side-effect surface, and do not expand into unrelated
repository-wide review.

### 5.4 Workflow

#### Step 1: Understand the Change

Establish intended behavior, requirements, changed files, important
interfaces, acceptance criteria, and constraints.

#### Step 2: Inspect the Actual Diff

Review what changed and why. Do not rely exclusively on a change summary or
implementation report.

#### Step 3: Investigate Potential Defects

Investigate a suspected issue only to establish whether it is material and
actionable.

#### Step 4: Classify Findings

Use these categories: **Blocking**, **Material**, **Non-blocking**, **Out of
scope** - defined in `prompt-overlay.md` `### 8.2 Finding Classification`.
Do not inflate severity.

#### Step 5: Report Actionable Findings

Every material finding states its **Location** (file, symbol or range),
**Evidence** (what shows it), **Problem** (what is wrong or risky), **Impact**
(why it matters), **Reproduction or reasoning** (how to confirm it) and
**Recommendation** (a remediation direction). A vague "this could be better"
without material impact is not a finding.

#### Step 6: Complete the Review

Summarize findings and the scope reviewed.

### 5.5 Reviewer Investigation Exit Criteria

Stop investigating a potential finding at a threshold in section 2.3.1, which
for this role means the behavior is confirmed or reasonably ruled out, its
relation to requirements or contracts is clear, its impact and severity can be
assessed, and the evidence supports an actionable conclusion.

Continue only when a material uncertainty prevents classification or a
reliable conclusion. Do not explore unrelated code to raise coverage.

### 5.6 Review Completion Criteria

See `prompt-overlay.md` `### 8.3 Review Completion`.

A review need not prove the absence of every hypothetical defect.

### 5.7 Avoid Review Loops

Do not repeat a review because another review might find another improvement.
After remediation, re-examine the affected code, verify the finding is
addressed, check adjacent behavior for regressions, and reopen broader review
only on new material evidence. See section 6.4.

### 5.8 Reviewer Boundaries

The Reviewer should not:
- Treat style preferences as blocking defects.
- Report hypothetical risks without a credible mechanism or impact.
- Expand scope without justification.
- Repeat completed review work without new evidence.
- Treat the absence of findings as proof the system is defect-free.

### 5.9 Reviewer Deliverable

Report the scope reviewed, the assessment, findings classified by severity
with evidence and locations, impact and remediation suggestions, areas not
reviewed, and whether completion criteria are satisfied. If no material
findings were identified, say so and describe the scope reviewed.

## 6. Role Handoffs

Role handoffs preserve evidence, ownership, and the current execution state.

### 6.1 Developer → Tester

Provide the Developer deliverable and the expected behavior to verify. The
Tester derives and executes the verification independently.

### 6.2 Developer → Reviewer

Provide the objective and requirements, the Developer deliverable, and the
validation performed. The Reviewer inspects the actual diff independently.

### 6.3 Tester or Reviewer → Developer

When a material issue is found, provide the finding, evidence and location,
impact and severity, and the expected remediation outcome. The Developer
addresses the finding within scope and reports the change.

### 6.4 Remediation → Verification

After remediation, identify the behavior that changed, re-run the finding's
tests, re-check affected contracts and regression-sensitive behavior, and
repeat review only for the affected scope or new material risks. Verification
must correspond to the remediated implementation.

## 7. Role Composition

Roles are independently assignable and composable, not a mandatory
three-worker pipeline. `prompt-overlay.md` `### 12.3 Roles` names the same
compositions.

- **Developer Only:** small, bounded, low-risk implementation.
- **Developer + Tester:** behavior needs explicit test coverage or regression
  verification.
- **Developer + Reviewer:** design, compatibility, correctness or security
  risks justify independent inspection of the implementation.
- **Developer + Tester + Reviewer:** complex or high-risk work; testing and
  review run in parallel when both inspect a stable implementation.
- **Tester and/or Reviewer Without Developer:** the assignment concerns an
  existing implementation, test coverage or independent assessment; the role
  owns no unrelated implementation.

## 8. Assignment and Reporting Contract

Each worker must understand the assignment before execution.

A complete assignment specifies every field the `swarm` tool description
lists (see `swarm-prompt.md`), plus a target list, an evidence budget, a stop
condition (the exit criteria below name), a report contract, and validation
expectations. A brief without a target list, an evidence budget, or a stop
condition is not ready to dispatch.

If essential information is missing, identify it; do not compensate with
unbounded investigation.

Every final report must distinguish work completed, evidence obtained,
validation performed, findings or failures, remaining uncertainty, and
uncompleted work. Requirements are carried by the todo the worker takes, not
by the chat message. See section 13.

## 9. Definition of Success

Engineering work succeeds when the objective is satisfied, changes stay in
scope, contracts and constraints are preserved, verification rests on actual
evidence, material risks and limitations are communicated, and the Coordinator
can evaluate the work.

## 10. Skill Availability and Execution

This Skill defines role procedures but does not guarantee injection into every
worker's context. The Coordinator must ensure each worker receives the
instructions for its assignment.

The craft Skills are separate and load on demand: a lane loads the Skill for
its role (`swarm-craft-developer`, `swarm-craft-tester`,
`swarm-craft-reviewer`), the core (`swarm-craft-shared`), and the language in
play (`swarm-craft-python`, `swarm-craft-java`, `swarm-craft-go`,
`swarm-craft-typescript`, `swarm-craft-rust`). The assignment names the Skills
a lane loads, as it names the files it may touch; a lane given none works
from this document alone.

When Skill availability or inheritance is uncertain, include the essential role
procedure, the scope and the acceptance criteria in the assignment, and do not
assume a worker has read this document.

Workers follow the active Jcode version's real capabilities and tool
restrictions.

**What a worker actually gets.** A worker runs in its own runtime, with a
**fresh tool registry** plus the MCP tools for its working directory, on the
**coordinator's model** unless `agents.swarm_model` sets another; the
coordinator's provider and auth route carry over only for the coordinator's
own model, and a spawn that would run a different model is refused. **Effort
is not per-call**: `agents.swarm_effort` pins it, and unset is `low`. The
`swarm` tool advertises twelve actions: `spawn`, `message`, `status`,
`plan_status`, `list`, `summary`, `await_members`, `stop`, `resume`, `retry`,
`list_models` and `list_swarms`. Jcode v1.8.0 has no shared board: the `todo`
list is the requirement of record, `bg` is the job list and `schedule` holds
the follow-ups. A rarely used tool arrives deferred on a provider with native
deferred loading, and `load_tools` is how a turn names the ones it needs. See
`prompt-overlay.md` `### 12.1 Mission and Ownership` and `#### 2.2.2
Tool-Call Budgets`.

## 11. Coordinator Practice

Practice that makes the policy above work; it does not change the policy.

- **Give every parallel lane its own file set.** An ownership list is
  advisory, not a lock: two workers handed the same files collide, so lanes
  sharing a file run in sequence.
- **Run the independent verification once, at acceptance.**
- **Put an open product decision in front of the human before you delegate.**
  A worker cannot make that call: ask once, up front, write the answer into
  the brief.
- **An assignment names every surface the worker may touch:** the files it may
  write, the commands it may run, the surfaces it must not touch. A worker
  that meets a surface it was not given stops and reports: it explores nothing
  and installs nothing into the host.
- **Name one test file per function in every brief.** The Developer owns the
  implementation smoke test, the Tester owns the requirement-clause file. The
  Tester's file cites the requirement each test covers; a requirement with no
  test is a reported coverage gap, never a silent pass.
- **Accept a worker's executed evidence as the evidence for that claim.**
  Re-run a check only when the files changed after that run.
- **Never poll with sleeps or wait loops.** Use `swarm await_members`. See
  `prompt-overlay.md` `### 12.7 Parallelism, Waiting, and Recovery`.
- **Keep one ledger row per round.** The `todo` list is the ledger: the lanes
  spawned, what each owns, the verdict, the evidence source.
- **Bound your own read phase.** Nothing bounds the coordinator's own reading.
  Before your first read, state the finite set you need and read only those; a
  named scope is not a licence to read the whole specification. The soft
  default is 45 tool calls before the first edit, scaled to the target set at
  5 tool calls per target item, with a floor of 20 and a cap of 45. See
  section 2.3.1, section 2.3.3, and section 2.3.4.
- **Bound your own verification phase.** Section 2.3.5's target set, end
  conditions and budget apply to you too.

### 11.1 Stopping a Lane That Overran Its Brief

A worker that has met its completion criteria and keeps searching will not
stop: message first, stop second. The ladder is `swarm list` -> `swarm message`
-> `swarm stop`; `prompt-overlay.md` `### 12.8 Enforcing a Lane's Bound` sets
out each step, including that `force` reaches sessions the coordinator does
not own and that the `todo` row records the completed targets, the targets
left unverified, and the remainder not covered.

`swarm list` shows each member's status, activity age, and whether it is
stalled: a `running` member with a fresh activity age works; one whose
activity age grows while its targets are covered is expanding scope. Name the
requirement the lane still owes and say it must not open new targets. The
ladder ends at the report: an overrunning lane is stopped and its overreach is
recorded, not negotiated.

`swarm stop` persists the session as closed and the transcript on disk keeps
what the worker wrote, so a stopped lane is not a total loss; the unwritten
remainder is lost, so stopping is last, not first. `swarm resume` continues a
live session; it cannot revive a stopped one, because the server reports no
live agent for that session and the lane needs a replacement spawn. `swarm
summary` reports a lane's recent tool calls; it takes a `target_session` and
returns its last ten by default.

## 12. Requirement Matching

This binds the Reviewer and any worker reporting against a requirement. For
every requirement, report one line: the requirement, a verdict, and the
evidence.
- `met`: the evidence shows the requirement is satisfied.
- `not met`: the evidence shows it is not.
- `not demonstrated`: no evidence either way.
- `not in scope`: the requirement was outside this assignment.

A verdict without evidence is `not demonstrated`, never `met`. The Tester's
`passed` / `failed` / `blocked` / `not-tested` map onto `met` / `not met` /
`not demonstrated` / `not demonstrated`.

Two checks: does the check discriminate (would it fail if the behaviour were
wrong), and is the behaviour the one the requirement asked for.

If your assignment carried no requirements, say so and report a gap; do not
invent requirements.

A review is complete only when every requirement carries a verdict and its
evidence, or is reported as `not demonstrated`; such a requirement blocks
acceptance until it is checked or waived with a reason. See section 5.6.

## 13. Requirement Handover

Jcode has no separate requirements file. The requirement lives in the todo the
worker takes, and that worker receives the todo's whole lane brief: its
status, its name and its description. The field is named `description` in the
todo tool, where a named todo rejects `id`, `content` and `details`; the
stored name behind `description` is `details`.

- The Coordinator writes the todo before dispatching: one per requirement, or
  one whose `description` carries a block per requirement. The field carries
  the requirement, the observable check that proves it, and its source:

  ```
  <the requirement>
      check: <what proves it>
      source: <the assignment | path:line | the behaviour that must not change>
  ```

- The brief names the todos it covers and does not repeat the requirement
  text: a copy in a chat message drifts. No worker authors requirements or
  copies requirement text in its own words.
- If the brief describes a requirement differently, or names one the todo does
  not define, the worker REPORTS THE CONFLICT and stops that requirement: it
  picks no winner and invents nothing; the requirement is `not demonstrated`
  until the conflict is resolved, and the other requirements are unaffected.
- A worker cites the requirement by the todo's `name`, the only identifier the
  todo list shows. A verdict without that citation is `not demonstrated`. A
  requirement whose todo cannot be read is `not demonstrated`, never `met`.
- A todo is authoritative only over the behaviour it names. The Coordinator
  reconciles it with existing tests before it is written; a requirement that
  contradicts an existing test is a conflict in its own right.
- A verdict leaves a todo state: `met` leaves the todo `completed`; `not met`
  leaves it `completed` with the failing evidence recorded. A requirement that
  cannot be evidenced is `not demonstrated`: the worker reports it and the
  Coordinator closes it that turn, with `cancel` and a non-empty reason, or by
  making it a blocker (`requires_user_auth`, `waiting_on` a running task, the
  goal's `cannot_complete`) so the lane pauses. It is never left open to be
  searched again.

## 14. Native Verification Surfaces

Jcode v1.8.0 verifies independently without a worker; prefer these over
spawning a critic (14.1).

- **`/autoreview`** reviews the session's actual changes (`git diff --stat`,
  focused file reads) and reports findings with severity and file paths. It
  takes `on`, `off`, `status`, and `now`; `now` launches it on demand.
- **`/autojudge`** is a completion manager: it decides whether the parent agent
  should keep going and says what to do next; it stops only when the intent
  has been carried through. It takes the same four arguments.
- **`/review` and `/judge`** are the one-shot forms: they launch a headed
  review or judge session on demand, without the end-of-turn trigger.

All are client-side TUI commands the user types: a worker or headless agent
cannot type them into the user's composer, and no tool exposes them to the
model. An agent needing independent verification asks for it in its report.
See `prompt-overlay.md` `### 12.4 Independent Verification`.

### 14.1 The end-of-turn trigger is mode-dependent

`[autoreview] enabled` and `[autojudge] enabled` are the *default* for the
session flag, nothing more. The automatic end-of-turn hook sits at the TUI's
local turn path and bails out when the app is a wire-connected client, which
the product TUI is, so there the flag is set but no reviewer spawns. The local
turn path is not dead code: `jcode ambient run-visible` builds a local app, so
the trigger fires there.

Consequences for a Reviewer:
- `/autoreview status` reporting "enabled" reports the flag, not evidence that
  a review ran. Use `/autoreview now` or `/review`, or read the diff and run
  the tests directly.
- Headless runs (`jcode run`, swarm workers, headless ambient cycles) have no
  TUI turn path, so the trigger cannot fire there either.

A long-running background task gets a `background_task_elapsed_review` nudge:
a runtime-progress nudge, never a code review, never independent verification.

The one-shot children are created with both flags disabled, so a review or
judge does not spawn a review or judge of its own.

These review the actual repo state, so they substitute for a Reviewer worker
rather than complement it; the finding classification applies.

The two paths are not interchangeable. The native surfaces inspect the
coordinator's working tree, so changes in isolated worktrees are not in it and
the native reviewer will not see them: verify per lane, or integrate first.
Use a Reviewer worker when what to review is not in the coordinator's tree, or
when the review needs a lens from the brief.
