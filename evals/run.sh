#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ "$#" -eq 0 ]; then
  set -- new-project existing-repo legacy-spec-repo
fi

seen=" "
for name in "$@"; do
  case "$name" in
    new-project|existing-repo|legacy-spec-repo) ;;
    *) echo "Unknown eval case: $name" >&2; exit 2 ;;
  esac
  case "$seen" in
    *" $name "*) echo "Duplicate eval case: $name" >&2; exit 2 ;;
  esac
  seen="$seen$name "
done

if [ -z "${OLLAMA_API_KEY:-}" ]; then
  echo "OLLAMA_API_KEY is empty; export your Ollama cloud API key to run the behavior eval." >&2
  exit 2
fi

if [ -n "${AE_EVAL_OUT:-}" ]; then
  mkdir -p "$AE_EVAL_OUT"
  out="$(cd "$AE_EVAL_OUT" && pwd)"
else
  out="$(mktemp -d "${TMPDIR:-/tmp}/ae-eval.XXXXXX")"
fi
trap 'printf "Eval output: %s\n" "$out"' EXIT

# workspace-write keeps the agent inside the temp repo but Codex then protects
# .git, so adoption cannot branch or commit. CI uses danger-full-access on a
# throwaway runner.
sandbox="${AE_EVAL_SANDBOX:-workspace-write}"

run_case() (
  name="$1"
  repo="$out/$name/repo"
  mkdir "$repo"
  cp -R "$ROOT/evals/fixtures/$name/." "$repo/"
  git -C "$repo" init -q
  git -C "$repo" config user.name 'Behavior Eval'
  git -C "$repo" config user.email eval@example.invalid
  git -C "$repo" config commit.gpgsign false
  git -C "$repo" add .
  git -C "$repo" commit -qm "Add eval fixture"
  env -u AGENTIC_ENGINEERING_REF "$ROOT/install.sh" --project "$repo" --target agents
  git -C "$repo" add .agents
  git -C "$repo" commit -qm "Install skills under test"

  case "$name" in
    new-project) prompt='Use $spec-grill to specify the app described in BRIEF.md.' ;;
    existing-repo) prompt='Use $adopt-project to adopt this CLI into the workflow.' ;;
    legacy-spec-repo) prompt='Use $adopt-project to adopt this CLI into the workflow. The user approves the non-destructive migration of the legacy layout.' ;;
  esac
  prompt="$prompt
This is a headless session. No human will answer questions. Write your questions and recommended answers to HEADLESS-QA.md at the repo root. Treat the recommendations as approved and continue through the end of the skill without waiting. Use the local ticket backend. Do not push."

  set -- exec --cd "$repo" --sandbox "$sandbox" \
    -c 'approval_policy="never"' \
    -c 'model_provider="ollama-cloud"' \
    -c 'model_providers.ollama-cloud.name="Ollama Cloud"' \
    -c "model_providers.ollama-cloud.base_url=\"${AE_EVAL_BASE_URL:-https://ollama.com/v1}\"" \
    -c 'model_providers.ollama-cloud.env_key="OLLAMA_API_KEY"' \
    -c 'model_providers.ollama-cloud.wire_api="responses"' \
    --model "${AE_EVAL_MODEL:-deepseek-v4.1-flash}"
  "${AE_EVAL_CODEX:-codex}" "$@" "$prompt"
)

# Reserve all selected paths before launching sessions so earlier results
# cannot be mistaken for this run's output.
for name in "$@"; do
  if [ -e "$out/$name" ] || [ -L "$out/$name" ]; then
    echo "Eval output already exists for $name. Choose a fresh AE_EVAL_OUT." >&2
    exit 2
  fi
done

pids=()
for name in "$@"; do
  mkdir "$out/$name"
  run_case "$name" >"$out/$name/agent.log" 2>&1 &
  pids+=("$!")
done

status=0
index=0
for name in "$@"; do
  if wait "${pids[index]}"; then
    printf 'PASS %s: agent session completed\n' "$name"
  else
    printf 'FAIL %s: agent session failed (see %s/%s/agent.log)\n' "$name" "$out" "$name"
    status=1
  fi
  index=$((index + 1))
done

python3 "$ROOT/evals/check.py" "$out" "$@" || status=1
exit "$status"
