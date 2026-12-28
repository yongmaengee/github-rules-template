#!/usr/bin/env bash
# 템플릿으로 만든 저장소에 파일로는 복사되지 않는 GitHub 설정을 적용한다.
#   - main · develop 브랜치 생성, 기본 브랜치 develop, 머지 후 브랜치 자동 삭제
#   - 라벨 (.github/labels.tsv)
#   - 룰셋 (.github/rulesets/*.json)
# 여러 번 실행해도 결과가 같다. 저장소 admin 권한과 gh 로그인이 필요하다.
#
# 사용법: scripts/setup.sh [owner/repo] [--skip-rulesets]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO=""
SKIP_RULESETS=0
for arg in "$@"; do
  case "$arg" in
    --skip-rulesets) SKIP_RULESETS=1 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    -*) echo "알 수 없는 옵션: $arg" >&2; exit 2 ;;
    *) REPO="$arg" ;;
  esac
done
if [ -z "$REPO" ]; then
  REPO="$(cd "$ROOT" && gh repo view --json nameWithOwner --jq .nameWithOwner)"
fi
echo "대상 저장소: $REPO"

# 1. 브랜치 -------------------------------------------------------------
default="$(gh api "repos/$REPO" --jq .default_branch)"
sha="$(gh api "repos/$REPO/git/ref/heads/$default" --jq .object.sha)"
for b in main develop; do
  if gh api "repos/$REPO/git/ref/heads/$b" --silent 2>/dev/null; then
    echo "브랜치 유지: $b"
  else
    gh api "repos/$REPO/git/refs" -f "ref=refs/heads/$b" -f "sha=$sha" --silent
    echo "브랜치 생성: $b ($default 기준)"
  fi
done

# 2. 저장소 설정 --------------------------------------------------------
gh api -X PATCH "repos/$REPO" -f default_branch=develop -F delete_branch_on_merge=true --silent
echo "기본 브랜치 develop, 머지 후 브랜치 자동 삭제 설정"

# 3. 라벨 ---------------------------------------------------------------
# GitHub이 새 저장소에 넣는 기본 라벨만 지운다. 직접 만든 라벨은 건드리지 않는다.
for l in "accessibility" "bug" "documentation" "duplicate" "enhancement" "good first issue" \
         "help wanted" "invalid" "question" "wontfix"; do
  gh label delete "$l" -R "$REPO" --yes 2>/dev/null && echo "기본 라벨 삭제: $l" || true
done
while IFS=$'\t' read -r name color desc; do
  [ -z "$name" ] && continue
  gh label create "$name" -R "$REPO" --color "$color" --description "$desc" --force >/dev/null
  echo "라벨 적용: $name"
done < "$ROOT/.github/labels.tsv"

# 4. 룰셋 ---------------------------------------------------------------
# 파일 이름(확장자 제외)이 JSON의 name과 같아야 한다.
failed=0
if [ "$SKIP_RULESETS" -eq 1 ]; then
  echo "룰셋 건너뜀 (--skip-rulesets)"
else
  for f in "$ROOT"/.github/rulesets/*.json; do
    name="$(basename "$f" .json)"
    # 조회가 실패하면 gh가 오류 본문을 stdout에 내보내므로, 성공했을 때만 id로 쓴다.
    if ! id="$(gh api "repos/$REPO/rulesets" --jq ".[] | select(.name == \"$name\") | .id" 2>/dev/null)"; then
      id=""
    fi
    if [ -n "$id" ]; then
      method=PUT; url="repos/$REPO/rulesets/$id"
    else
      method=POST; url="repos/$REPO/rulesets"
    fi
    if err="$(gh api -X "$method" "$url" --input "$f" --silent 2>&1)"; then
      echo "룰셋 적용: $name"
    else
      failed=1
      echo "룰셋 적용 실패: $name" >&2
      echo "  $err" >&2
      echo "  무료 플랜의 비공개 저장소는 룰셋을 쓸 수 없다. 저장소를 공개하거나 플랜을 올린 뒤 다시 실행한다." >&2
    fi
  done
fi

echo "완료: https://github.com/$REPO"
exit "$failed"
