#!/usr/bin/env bash
# Generate images through Vercel AI Gateway. Key: AI_GATEWAY_API_KEY in $TC_ENV (default ./.env, git-ignored,
# never printed). BACKGROUND=transparent asks for a PNG with alpha (models that support it).
# usage: tools/imagegen.sh <out_prefix> <prompt_file> [size=1024x1024] [model=openai/gpt-image-2] [reference.png ...]
# With reference images it uses /v1/images/edits (style reference); otherwise /v1/images/generations.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; source "${TC_ENV:-.env}"; set +a
: "${AI_GATEWAY_API_KEY:?missing in .env}"
OUT=$1; PROMPT_FILE=$2; SIZE=${3:-1024x1024}; MODEL=${4:-openai/gpt-image-2}; shift 4 || shift $#
mkdir -p "$(dirname "$OUT")"
RESP=$(mktemp -p tmp)
if [ $# -gt 0 ]; then
  args=(); for r in "$@"; do args+=(-F "image[]=@$r"); done
  curl -sS https://ai-gateway.vercel.sh/v1/images/edits \
    -H "Authorization: Bearer $AI_GATEWAY_API_KEY" \
    -F "model=$MODEL" -F "size=$SIZE" -F "quality=${QUALITY:-high}" -F "background=${BACKGROUND:-auto}" -F "output_format=png" --form-string "prompt=$(cat "$PROMPT_FILE")" "${args[@]}" > "$RESP"
else
  jq -n --arg m "$MODEL" --arg p "$(cat "$PROMPT_FILE")" --arg s "$SIZE" \
    '{model:$m, prompt:$p, size:$s, quality:($ENV.QUALITY // "high"), background:($ENV.BACKGROUND // "auto"), output_format:"png", n:1, response_format:"b64_json"}' |
  curl -sS --fail-with-body https://ai-gateway.vercel.sh/v1/images/generations \
    -H "Authorization: Bearer $AI_GATEWAY_API_KEY" -H "Content-Type: application/json" -d @- > "$RESP"
fi
n=$(jq '.data | length' "$RESP")
for i in $(seq 0 $((n - 1))); do
  jq -r ".data[$i].b64_json" "$RESP" | base64 -d > "${OUT}_$i.png"
  echo "${OUT}_$i.png"
done
jq -c '.usage // empty' "$RESP" || true
rm -f "$RESP"
