# github-rules-template

브랜치 · 커밋 · 이슈 · PR · 라벨 · 브랜치 보호 규칙을 새 저장소에 한 번에 넣기 위한 템플릿 저장소다.

## 새 저장소 만들기

```bash
gh repo create <이름> --private --template yongmaengee/github-rules-template --clone
cd <이름>
./scripts/setup.sh
```

GitHub 웹에서는 이 저장소의 **Use this template** 버튼으로 만든 뒤, 클론해서 `./scripts/setup.sh`를 실행한다.

템플릿은 **파일만** 복사한다. 라벨 · 룰셋 · 저장소 설정은 복사되지 않으므로 `setup.sh`를 반드시 한 번 실행한다.

## 들어 있는 것

| 경로 | 내용 | 적용 방식 |
| --- | --- | --- |
| `.github/CONTRIBUTING.md` | 담당 영역, Git Flow 브랜치, 커밋 형식, 이슈 · PR 작성 규칙, CI · 봇 리뷰 확인 | 파일 복사 |
| `AGENTS.md` | AI 에이전트용 작업 규칙 | 파일 복사 |
| `.github/ISSUE_TEMPLATE/task.md`, `.github/pull_request_template.md` | 이슈 · PR 본문 양식 | 파일 복사 |
| `.github/workflows/ci.yml` | 룰셋이 요구하는 `build` 잡만 있는 최소 CI | 파일 복사 |
| `.coderabbit.yaml` | CodeRabbit 한국어 리뷰 설정 | 파일 복사 (앱 설치는 별도) |
| `.claude/settings.json` | Claude Code의 커밋 · PR 기여 표기 끄기 | 파일 복사 |
| `.github/labels.tsv` | 라벨 15개 (이름, 색, 설명) | `setup.sh` |
| `.github/rulesets/protect-main-develop.json` | `main` · `develop` 삭제 금지, force push 금지, PR 필수, `build` 체크 필수 | `setup.sh` |

`setup.sh`는 이 밖에 `main` · `develop` 브랜치를 만들고, 기본 브랜치를 `develop`으로, 머지 후 브랜치 자동 삭제를 켠다. 여러 번 실행해도 결과가 같다.

```bash
./scripts/setup.sh                  # 현재 폴더의 저장소에 적용
./scripts/setup.sh owner/repo       # 다른 저장소에 적용
./scripts/setup.sh --skip-rulesets  # 룰셋 제외
```

## 만든 뒤 직접 고칠 것

- `.github/CONTRIBUTING.md` 1장의 담당 영역 표. 영역을 바꾸면 5장 라벨 표와 `.github/labels.tsv`도 함께 고치고 `setup.sh`를 다시 실행한다.
- `AGENTS.md` 1장 프로젝트 개요.
- `.github/workflows/ci.yml`의 `build` 잡을 실제 빌드 · 테스트 명령으로 교체한다. 잡 이름 `build`는 유지한다.
- 이 `README.md`를 프로젝트 README로 교체한다.
- CodeRabbit을 쓰려면 저장소에 앱을 설치한다.

## 제한

- 룰셋은 무료 플랜의 **비공개** 저장소에서는 쓸 수 없다. 이 경우 `setup.sh`는 나머지를 적용한 뒤 룰셋 실패를 알리고 종료 코드 1로 끝난다.
- 룰셋은 승인 수를 요구하지 않는다(PR 경유만 강제). 리뷰 승인을 강제하려면 JSON의 `required_approving_review_count`를 올린다.
- Projects 연결은 자동화하지 않는다.
