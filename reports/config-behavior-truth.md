# The config must mean what it says: the behaviour truth of `config/config.toml`

Round R-36, 2026-12-17. The requirement of record is
`.swarm/requirements/config-behavior-truth.md`. This report is the behaviour
table for the configuration file.

Every row names the evidence that settles it: a jcode v1.8.0 `file:line`, or
the output of a command this repository runs. A row whose evidence could not
be produced is marked **NOT COVERED**, with the reason.

## The question this round asked

R-35 (commit `0cb6b4b`) made `config/config.toml` the source of truth and
schema-valid: every key in it exists in the jcode v1.8.0 schema, and each
pinned key carries the reason it is pinned. R-35 checked the file against the
**schema**. It did not check the file against the **behaviour**.

So this round asked one question of every line of the file: **does this line
do what its comment says it does?** A key that parses is not a key that
works. A key the running mode never reads is a lie in the file's own house
style. Seven lines failed.

## The gaps

| # | gap | evidence | fix |
| --- | --- | --- | --- |
| F1 | The `[compaction]` block pinned **nine** keys that `mode = "reactive"` never reads — `lookahead_turns`, `ewma_alpha`, `proactive_floor`, `min_samples`, `stall_window`, `min_turns_between_compactions`, `topic_shift_threshold`, `relevance_keep_threshold`, `goal_window_turns` — and pinned **neither** of the two it does. Four of the nine carried the f32 rendering noise of a paste: `ewma_alpha = 0.30000001192092896`, `proactive_floor = 0.4000000059604645`, `topic_shift_threshold = 0.44999998807907104`, `relevance_keep_threshold = 0.6499999761581421`. | `crates/jcode-base/src/compaction.rs:947-971` — `should_compact_with` reads `effective_reactive_threshold()` and `effective_reactive_threshold_tokens()` and nothing else in the Reactive arm; the Proactive arm (`:589-630`) and the Semantic arm (`:636-722`) own the rest | The block keeps `mode = "reactive"` and pins the two keys that mode reads, at jcode's own values (`crates/jcode-base/src/config/default_file.rs:504-518`). The nine are gone, the f32 noise with them. The comment names the per-provider override and says why the percentage threshold is the arm that fires under this provider: the minimax window is 204,800 tokens (`crates/jcode-provider-core/src/models.rs:432-433`) and the token threshold sits above it. |
| F2 | The `[launch_hotkeys]` block pinned two entries. A non-empty `entries` list **replaces** jcode's built-in chords, so `$LAST_DIR`, `$LAST_REPO` and the Windows `Win+Shift+F23` chord were gone. Worse, the first entry named `~/Project/lazible-jcode`, which does not exist on this host (the repository is at `D:\project\lazible-jcode`): `resolve_target_dir` falls back to `$HOME` for a missing target, so the chord opened the home directory under the repository's name. | `crates/jcode-setup-hints/src/launch_hotkeys.rs:165-210` (the entries win), `:138-158` (the built-in list), `:212-230` (the `$HOME` fallback); `crates/jcode-setup-hints/src/windows_setup.rs:117-126` (the Windows chord), `:127-133` (it is added only when no entry is pinned) | The entries are gone, so the built-in chords stand. `enabled = true` stays (unset means enabled), and `imported = true` stays, because jcode's one-time bake of a chord-to-directory layout (`crates/jcode-base/src/config/config_file.rs:331-356`) would otherwise write a section the installer — which copies this file over the jcode home on every run — wipes on the next install. The comment names the three chords, the Windows chord, the sentinels and the fallback that made the old entry open the wrong directory. |
| F3 | `safety.ntfy_topic = ""` violated the file's own rule. The field is an `Option<String>`, so `""` is `Some("")`, not unset — and jcode would post to `https://ntfy.sh/` with no topic. | `crates/jcode-config-types/src/lib.rs:1391` (the type), `:1455` (the default is `None`); `crates/jcode-app-core/src/notifications.rs:214-216` (`format!("{}/{}", self.config.ntfy_server, topic)`) | The key is unset, with the reason in the comment and the real source named: `JCODE_NTFY_TOPIC` (`crates/jcode-base/src/config/env_overrides.rs:715-716`). |
| F4 | Two overrides the file did not explain. `ambient.allow_api_keys = true` is parsed by v1.8.0 and **read by nothing**: the ambient runner has no key or OAuth branch. `notifications.turn_complete_sound = "Glass"` is "Ignored on non-macOS platforms", so on this Windows host it does nothing. | The whole `crates/` tree mentions `allow_api_keys` three times — the field (`crates/jcode-config-types/src/lib.rs:1312`), the default (`:1335`) and jcode's own default file (`crates/jcode-base/src/config/default_file.rs:845`); `crates/jcode-config-types/src/lib.rs:1368-1371` (the sound) and `default_file.rs:770-772` (jcode writes it commented out) | Both are commented out, each with the reason. |
| F5 | `tools.profile = ""` and `acp.tool_profile = "acp"` are the legacy spellings of the same thing: "" and "acp" both mean the full tool set. jcode's own default file writes `"full"` for both. | `crates/jcode-base/src/config.rs:770-808` (the profile strings), `crates/jcode-base/src/config_tests.rs:646-663` (`tool_config_acp_profile_is_the_full_toolset` loops over `["acp","ACP","full",""]`), `crates/jcode-base/src/config/default_file.rs:475`, `:520-528` | Both read `"full"`, the spelling jcode's own file writes, and the comment names the legacy name and the other two values. |
| F6 | `websearch.prefer_native` was never written, so a reader could not tell that the local tool is the one that runs. It is real and env-overridable, and it replaces the local tool with the provider's own server-side search — but only on an Anthropic first-party API or an OpenAI Responses route. The pinned provider is `minimax`, so the local engine runs either way. | `crates/jcode-config-types/src/web_search.rs:134-139` (the doc), `:168` (default true), `:182-186` (`native_enabled()`); `crates/jcode-base/src/config/env_overrides.rs:624`; `crates/jcode-provider-anthropic-runtime/src/native_web_search.rs:82`, `crates/jcode-provider-openai-runtime/src/native_web_search.rs:66` | The key is pinned `true`, with the routes that would change the tool named, and the price of native search on an Anthropic API key. |
| F7 | `provider.default_model = "MiniMax-M3"` is honoured only on an **exact** match against the provider's catalog. jcode's static minimax catalog lists `MiniMax-M2.7` down to `MiniMax-M2` and no `MiniMax-M3`; the live catalog is the authenticated `/models` endpoint, and a configured default the live catalog does not offer is replaced by the catalog's own first pick after login. | `crates/jcode-base/src/provider_catalog.rs:608-620` (the static list), `:608-611` (the live endpoint is authenticated); `crates/jcode-base/src/auth/lifecycle.rs:225-258` (`provider_model_to_select_after_auth_with_configured_default`); `crates/jcode-provider-metadata/src/catalog.rs:341-350` (`MINIMAX_PROFILE`, `default_model` `MiniMax-M2.7`) | The value is unchanged — it is the id the user wants, and it runs while the live catalog offers it — and the comment now states the exact-match rule, the static catalog and the live endpoint, so the reader knows when it is the one that runs. |

Two `[provider]` keys are also parsed and ignored under the pinned provider,
and the block now says so: `openai_service_tier` is gated in the first-party
OpenAI runtime (`crates/jcode-provider-openai-runtime/src/lib.rs:985-1039`)
and `openai_reasoning_effort` is honoured on the OpenAI-compatible route only
for the zai profile (`crates/jcode-provider-openrouter-runtime/src/lib.rs:864-870`).
Neither reaches a request under `minimax`.

## What the config looks like now

| section | change |
| --- | --- |
| `[compaction]` | `mode = "reactive"`, `reactive_threshold = 0.80`, `reactive_threshold_tokens = 400000`; the nine inert keys are gone |
| `[launch_hotkeys]` | the two pinned entries are gone; `enabled = true` and `imported = true` remain, with the reason |
| `[safety]` | `ntfy_topic` is unset, with the reason and the env override named |
| `[ambient]` | `allow_api_keys` is commented out, with the reason |
| `[notifications]` | `turn_complete_sound` is commented out, with the reason |
| `[tools]`, `[acp]` | `profile = "full"` and `tool_profile = "full"` |
| `[websearch]` | `prefer_native = true`, with the routes named |
| `[provider]` | the same keys, with what each one reaches written down |

The file is 16,177 bytes and 23 sections; it parses under `tomllib`.

## What the README says now

- The configuration section gained the behaviour table above, in prose, with
  the same `file:line` evidence.
- The ntfy paragraph in the safety section now says the topic is **unset**,
  not empty, and names the environment override — the sentence was the one
  place the README repeated the file's old mistake.
- The schema claim now says the round that wrote the file checked it against
  the jcode tree, instead of attributing it to the repository's own check,
  which does not do that.
- The Verification section now says plainly that the schema check and the
  126-row contract replay live in the rounds' tooling, not in `scripts/`, and
  why the installer cannot run them.

## The checks that ran

| check | result |
| --- | --- |
| `bash -n` on `scripts/install`, `scripts/common.sh`, `scripts/uninstall` | `SYNTAX_OK` |
| the 126-row protected-string contract replay (`.swarm/r34-contract.sh`) | `rows: 126 / failing now: 0 / of which already failing at HEAD: 0` |
| the v1.8.0 schema check (`.swarm/r34-c2-check.py`) | exit 0, `NO UNKNOWN KEYS`, 23 sections resolved |
| the tier↔config agreement check (`.swarm/r35-agreement-check.py`) | exit 0, `NO DISAGREEMENT`, 12 tier-named keys |
| the throwaway-jcode-home install (`.swarm/r34-install-test.sh`) | `verify: 7 passed, 0 failed, 0 warnings`, `CHECK_EXIT=0`, and the installed config parses |
| `tomllib` on the edited config | 23 sections; `websearch.prefer_native` true, `tools.profile` full, `acp.tool_profile` full, `compaction` = reactive/0.8/400000, `launch_hotkeys` = enabled/imported, `ntfy_topic` absent, `allow_api_keys` absent, `turn_complete_sound` absent |
| the tier byte sizes | 6,049 / 28,544 / 31,685 — unchanged, and the README's figures still match |
| `git diff --stat` | `README.md` and `config/config.toml` only, 171 insertions and 33 deletions |

## What this round does not cover

- The live MiniMax catalog. The round states the exact-match rule and the
  static catalog; it does not query the authenticated `/models` endpoint, so
  whether `MiniMax-M3` is on it today is **NOT COVERED**.
- jcode outside the v1.8.0 tree at `D:\project\jcode`.
- The historical gates that live only in the file history at `39ce723`.
- The nine untracked scratch files at the repository root. They are not part
  of the round and stay uncommitted.
