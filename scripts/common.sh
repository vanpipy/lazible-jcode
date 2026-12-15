# common.sh : shared by scripts/install and scripts/uninstall
#
# This file is sourced, never executed. It holds what the scripts share:
# the path set, the --help printer, the log prefix, and the removed-key
# guard that scripts/install runs against a config file. The guard is
# here because it has to be callable on its own, against any config
# file; anything else used by one script alone stays in that script.
#
# Sourcing is safe here because $0 is always the entry script, not this
# file. usage() reads the header comment of $0, so each script still
# prints its own help text, and log() derives its prefix from $0 too.

# shellcheck shell=bash
# The variables below are consumed by whichever script sources this file,
# which shellcheck cannot see. They are deliberately not exported.
# shellcheck disable=SC2034

set -euo pipefail

# Basename of the entry script: "install" or "uninstall". Used only as a
# log prefix, so it matches the [install] / [uninstall] tags both scripts
# have always printed.
SCRIPT_NAME="$(basename "$0")"

REPO="$(cd "$(dirname "$0")/.." && pwd)"

# The jcode home, resolved once, the way jcode resolves it.
#
# jcode reads JCODE_HOME verbatim when that variable is set, and falls back
# to $HOME/.jcode otherwise (crates/jcode-storage/src/lib.rs:164-171). The
# config file is <jcode home>/config.toml
# (crates/jcode-base/src/config/config_file.rs:26) and the skills root is
# <jcode home>/skills (crates/jcode-base/src/skill.rs:290-296).
#
# Every path below is derived from this one value, so the install lands
# where jcode reads. With the paths hard-coded to $HOME/.jcode, a user who
# sets JCODE_HOME gets a config and a set of skills that jcode never looks
# at, and the install silently does nothing useful.
#
# An EMPTY JCODE_HOME counts as unset: jcode would take it as an empty
# relative path, and the install must not write into whatever directory the
# script happens to run in.
JCODE_HOME_DIR="${JCODE_HOME:-$HOME/.jcode}"
JCODE_CONFIG="$JCODE_HOME_DIR/config.toml"
SKILLS_HOME="$JCODE_HOME_DIR/skills"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lazible-jcode"
STATE_FILE="$STATE_DIR/state.json"

# How the jcode home is spelled in a message the reader will copy.
#
# The default home has always been printed as ~/.jcode, and that is what the
# scripts still say. A redirected home has no tilde form, so its real path is
# printed instead.
if [[ -z "${JCODE_HOME:-}" ]]; then
    JCODE_HOME_LABEL="~/.jcode"
else
    JCODE_HOME_LABEL="$JCODE_HOME_DIR"
fi

# Config keys jcode v1.8.0 removed.
#
# jcode ignores an unknown config key SILENTLY: no error, no warning
# (crates/jcode-config-types/src/serde_lenient.rs:103-106 proves that a
# removed key is ignored and the rest of the file still parses). A key in
# this list is a setting that looks live and does nothing, and jcode will
# never say so. This list is what turns that silence into a failed check.
#
# section.key, as the key appears in the TOML:
#   display.diff_line_wrap     removed, no equivalent
#     crates/jcode-config-types/src/display.rs:12-149
#   display.overscroll_status  removed, no equivalent
#     crates/jcode-config-types/src/display.rs:12-149;
#     crates/jcode-config-types/src/serde_lenient.rs:103-106 names it
#   agents.swarm_strip_layout  removed, no equivalent
#     crates/jcode-config-types/src/lib.rs:595-678 has no such field
#
# shellcheck disable=SC2034
REMOVED_CONFIG_KEYS=(
    "display.diff_line_wrap"
    "display.overscroll_status"
    "agents.swarm_strip_layout"
)

# Print every key the config at "$1" carries that jcode v1.8.0 removed.
#
# One "section.key" per line on stdout. Returns 1 when such a key was
# found and 0 when the config is clean. Returns 2 when the config could
# not be read or parsed at all: a config that cannot be parsed cannot be
# proven clean, so the caller has to treat 2 as a failure too.
#
# The read goes through tomllib, the parser the installer already depends
# on (python3 3.11+), because a text search would also match a key that
# only appears in a comment -- and a comment is exactly what a note about
# a removed key looks like.
find_removed_config_keys() {
    # Exit codes: 0 = no removed key, 1 = at least one removed key (the
    # keys are printed one per line), 2 = the file could not be read or
    # parsed.
    python3 - "$1" "${REMOVED_CONFIG_KEYS[@]}" <<'PY'
import sys
import tomllib

path = sys.argv[1]
removed = sys.argv[2:]

try:
    with open(path, "rb") as handle:
        data = tomllib.load(handle)
except OSError as exc:
    print(f"{path}: cannot be read: {exc}", file=sys.stderr)
    sys.exit(2)
except tomllib.TOMLDecodeError as exc:
    print(f"{path}: does not parse: {exc}", file=sys.stderr)
    sys.exit(2)

found = []
for key in removed:
    section, _, name = key.partition(".")
    values = data.get(section)
    if isinstance(values, dict) and name in values:
        found.append(key)

for key in found:
    print(key)
sys.exit(1 if found else 0)
PY
}

usage() {
    # Print the leading comment block of the entry script, whatever length
    # it happens to be. $0 is install or uninstall, never common.sh.
    awk 'NR==1 {next} /^#/ {sub(/^# ?/, ""); print; next} NR>1 {exit}' "$0"
    # The header names the default home. A redirected home is not the
    # default, so it is named here.
    if [[ -n "${JCODE_HOME:-}" ]]; then
        echo ""
        echo "jcode home: $JCODE_HOME_DIR (JCODE_HOME is set)"
    fi
    exit 0
}

log() { echo "[$SCRIPT_NAME] $*"; }

err() { echo "[$SCRIPT_NAME] ERR: $*" >&2; }

# Is "$1" inside this repo, once symlinks are resolved?
#
# The repo holds the source of truth. Neither script may write into it or
# delete from it, because a symlink in the way would turn a normal install
# into a repo corruption. The check resolves the path first, so a jcode home
# symlinked back at the repo is caught too.
#
# readlink -m is used rather than -f: -f fails outright when a parent
# component does not exist, and the paths checked here routinely do not exist
# yet. -m resolves what it can and normalises the rest, which is exactly
# what a "where would this land" question needs.
inside_repo() {
    local target resolved
    target="$(readlink -m -- "$1" 2>/dev/null)" || return 1
    resolved="$(readlink -m -- "$REPO" 2>/dev/null)" || return 1
    [[ -n "$target" && -n "$resolved" ]] || return 1
    [[ "$target" == "$resolved" || "$target" == "$resolved"/* ]]
}

# Refuse to touch any of the given paths, if any of them resolves inside
# this repo.
#
# The check belongs here rather than in either script, because the two
# scripts must agree on exactly what the rule is. One script protecting the
# repo while the other does not is the failure mode this prevents.
guard_outside_repo() {
    local p
    for p in "$@"; do
        if inside_repo "$p"; then
            err "$p resolves inside this repo"
            err "$SCRIPT_NAME refuses to touch it. Fix the symlink first:"
            err "  rm $p && mkdir -p $p"
            exit 1
        fi
    done
}

# Refuse to REMOVE any of the given paths, if removing them would touch
# something inside this repo.
#
# There are two ways a removal can land inside the repo, and they need
# two different checks.
#
# CHECK 1: the path itself resolves inside the repo.
#
#   <jcode home>/skills/swarm-engineering -> <repo>/config/skills/swarm-engineering
#
# The target resolves into the repo. rm -rf on that path removes the
# SYMLINK and not the repo's directory, so no harm happens, but the
# shape is still a redirect into the repo and is worth refusing.
#
# CHECK 2: the ENTRY lives inside the repo, even though the path points
# out of it.
#
#   <jcode home>/skills          -> <repo>/config/skills
#   <repo>/config/skills/<skill> -> a directory OUTSIDE the repo
#
# The skill target $SKILLS_HOME/<skill> resolves to a directory outside
# the repo, so check 1 sees nothing wrong with it. But rm does not
# follow a final symlink: it removes the ENTRY, and that entry is the
# repo's own <repo>/config/skills/<skill>. Without check 2 the
# uninstaller deletes a file out of the repo and reports success.
#
# Check 1 asks "where does this path point". Check 2 asks "where does
# this entry live", which is the resolved parent plus the literal
# basename. The two disagree exactly in the dangerous case, so both run.
#
# Refusing on check 1 even though rm would be harmless there is
# deliberate. A redirect into the repo is a broken setup either way, and
# a refusal is cheap while a repo deletion is not.
#
# The parent is resolved with readlink -m, the same way inside_repo does
# it, so the two agree on how a path is normalised.
inside_repo_for_removal() {
    local parent resolved
    parent="$(dirname -- "$1")"
    # Resolve the PARENT only. Resolving the target itself would follow
    # the final symlink and then answer the wrong question: the entry rm
    # removes is the one named by the parent plus the literal basename,
    # not the thing that basename happens to point at.
    parent="$(readlink -m -- "$parent" 2>/dev/null)" || return 1
    resolved="$(readlink -m -- "$REPO" 2>/dev/null)" || return 1
    [[ -n "$parent" && -n "$resolved" ]] || return 1
    [[ "$parent" == "$resolved" || "$parent" == "$resolved"/* ]]
}

guard_outside_repo_for_removal() {
    local p
    for p in "$@"; do
        if inside_repo "$p"; then
            err "$p resolves inside this repo"
            err "$SCRIPT_NAME refuses to remove it. Fix the symlink first:"
            err "  rm $p && mkdir -p $p"
            exit 1
        fi
        if inside_repo_for_removal "$p"; then
            err "$p lives inside this repo"
            err "$SCRIPT_NAME refuses to remove it. Fix the symlink first:"
            err "  rm $p && mkdir -p $p"
            exit 1
        fi
    done
}
