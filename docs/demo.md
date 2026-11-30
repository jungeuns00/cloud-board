# Cloud Board 시연 가이드 (5분)

> 핵심: **시연 시작하자마자 push** 해 두고, CI 빌드(약 2~3분)가 도는 동안 다른 기능을 보여 준 뒤 마지막에 CI/CD 결과를 확인한다.

---

## A. 발표 전날까지 할 일

### A-1. 백업 영상 녹화
인터넷이 안 되거나 클러스터가 안 뜰 때 틀 영상이다. 아래 D장 대본대로 한 번 진행하면서 녹화한다.

1. `Cmd + Shift + 5` → 아래 막대에서 **전체 화면 기록** → **기록**
2. 끝나면 메뉴 막대 오른쪽의 ⏹ 버튼 → 데스크탑에 `화면 기록 ….mov` 로 저장됨
3. 파일 이름을 `시연_백업.mov` 로 바꿔 둔다.

### A-2. 연습 두 번
D장 대본대로 실제로 해 보고 시간을 잰다. 5분이 넘으면 ②의 수정 단계를 빼면 된다.

---

## B. 발표 10분 전

### B-1. 기본 준비
1. 충전기 연결, **학교 와이파이 연결** (GitHub push 와 Cloud Run 호출에 인터넷 필요)
2. `Cmd + Space` → `Docker` 입력 → Enter → Docker Desktop 실행
3. 메뉴 막대의 고래 아이콘 움직임이 멈출 때까지 1~2분 기다린다.

### B-2. 터미널 열기
1. `Cmd + Space` → `터미널` 입력 → Enter
2. `Cmd + +` 를 3번 눌러 글씨를 키운다.
3. 아래 명령을 한 줄씩 붙여 넣고 Enter.

프로젝트 폴더로 이동:
```bash
cd ~/cloud-board
```

GitHub 의 최신 상태 받기 (CI 가 자동으로 만든 커밋 때문에 꼭 필요):
```bash
git pull --rebase
```

시연 준비 스크립트 실행 (포트포워딩 켜기, 잠자기 방지, 비밀번호 출력):
```bash
./scripts/demo-up.sh
```

정상이면 이렇게 나온다.
- 게시판 Pod 5개가 모두 `Running`
- `cloud-board   Synced   Healthy`
- 아래쪽에 접속 주소와 ArgoCD 비밀번호

**"클러스터에 연결할 수 없습니다"** 가 나오면:
```bash
docker start cloud-board-control-plane cloud-board-worker
```
1분 기다린 뒤 `./scripts/demo-up.sh` 를 다시 실행한다.

### B-3. 접속 확인 (선택)
네 주소가 모두 `200` 이면 정상이다.
```bash
for u in http://localhost:8080 https://localhost:8443 http://localhost:3000/login http://localhost:9090/-/ready; do echo "$u $(curl -sk -o /dev/null -w '%{http_code}' $u)"; done
```

### B-4. 화면 정리
ArgoCD 비밀번호를 메모한 뒤, 터미널 화면을 지운다 (비밀번호가 화면에 안 보이게).
```bash
clear
```

---

## C. 띄워 둘 화면 (Chrome 탭 6개, 이 순서대로)

각 탭에서 `Cmd + +` 를 1~2번 눌러 확대해 둔다.

| 탭 | 주소 | 준비 |
|---|---|---|
| ① 보고서 | 터미널에서 `open "docs/60201707_정은수 프로젝트 보고서.pdf"` → 2쪽 | 아키텍처 그림이 보이게 |
| ② 게시판 | http://localhost:8080 | 없음 |
| ③ GitHub Actions | https://github.com/jungeuns00/cloud-board/actions | GitHub 로그인 상태 확인 |
| ④ ArgoCD | https://localhost:8443/applications/argocd/cloud-board | 아래 참고 |
| ⑤ Grafana | http://localhost:3000/d/cloud-board/cloud-board | 아래 참고 |
| ⑥ Cloud Run 로그 | https://console.cloud.google.com/run/detail/asia-northeast3/board-filter/logs?project=cloud-board-515910 | Google 로그인 상태 확인 |

**④ ArgoCD**
1. "연결이 비공개로 설정되어 있지 않습니다" 경고 → **고급** → **localhost(안전하지 않음)(으)로 이동**
2. Username `admin`, Password 는 B-2 에서 메모한 값 → **SIGN IN**
3. cloud-board 트리 화면이 보이면 완료

**⑤ Grafana**
1. Email or username `admin`, Password `admin-demo` → **Log in**
2. 오른쪽 위 시간 범위가 **Last 30 minutes** 인지 확인

**⑥ Cloud Run**
1. 위쪽 프로젝트 이름이 `cloud-board` 인지 확인
2. `board-filter` 서비스의 **로그** 화면이 보이면 완료

### 터미널 창에 미리 써 둘 명령 (메모장에 복사)
시연 중에는 아래 4개만 복사해서 붙여 넣는다.

**[명령 1] 제목 바꾸고 push** — 제목이 현재 시각(예: `Cloud Board 14:05`)으로 바뀐다. 연습 때도 그대로 다시 쓸 수 있다.
```bash
git pull -q --rebase && sed -i '' "s|<h1>[^<]*</h1>|<h1>Cloud Board $(date +%H:%M)</h1>|" frontend/index.html && git commit -qam "제목 변경 $(date +%H:%M)" && git push -q && echo "push 완료"
```

**[명령 2] k8s 상태**
```bash
kubectl -n board get deploy,pod,svc,pvc
```

**[명령 3] DB 확인**
```bash
kubectl -n board exec postgres-0 -- psql -U board -d board -c 'select id, title, author from posts order by id;'
```

**[명령 4] ArgoCD 상태 + 새 Pod 확인**
```bash
kubectl -n argocd get applications && kubectl -n board get pods
```

---

## D. 5분 대본

### ① 소개 + push (0:00–0:30) — 탭 ① 보고서 2쪽

> 안녕하세요, 정은수입니다. 제 프로젝트는 쿠버네티스에 올린 게시판 서비스 Cloud Board입니다.
> 프론트엔드는 nginx, 백엔드는 FastAPI, DB는 PostgreSQL이고, 각각 별도 컨테이너와 Deployment로 로컬 kind 클러스터에 배포했습니다.
> GitHub에 push하면 GitHub Actions가 이미지를 빌드하고 ArgoCD가 자동 배포합니다. 모니터링은 Prometheus와 Grafana, 서버리스는 Google Cloud Run으로 욕설 필터를 붙였습니다.

👉 터미널로 가서 **[명령 1]** 붙여 넣고 Enter → `push 완료` 확인

> CI/CD 확인을 위해 지금 프론트엔드 제목을 바꿔서 push해 두고, 빌드되는 동안 다른 기능부터 보여드리겠습니다.

👉 탭 ④ ArgoCD 로 가서 트리를 10초 정도 보여 준다.

> 지금 배포된 구조입니다. frontend와 backend Deployment가 각각 Pod 2개를 띄우고, postgres는 StatefulSet과 PVC로 데이터를 저장합니다. 마지막에 push한 변경이 이 화면에 어떻게 반영되는지 다시 보여드리겠습니다.

### ② 게시판 CRUD (0:30–1:30) — 탭 ② 게시판

1. 작성자 `정은수`, 제목 `발표 시연`, 내용 `안녕하세요` 입력 → **등록**
   > 글을 작성하면 목록에 바로 나타납니다.
2. 목록에서 **발표 시연** 클릭 → 위에 상세 내용이 뜸 → **수정** → 내용을 `수정했습니다` 로 바꿈 → **수정 저장**
   > 상세 보기에서 수정할 수 있고, 수정 시각도 바뀝니다.
3. **삭제** → 확인 창에서 **확인**
   > 삭제하면 목록에서 사라집니다. 목록 조회, 작성, 수정, 삭제가 모두 동작합니다.

### ③ 서버리스 (1:30–2:10) — 탭 ② → ⑥

1. 탭 ② 에서 작성자 `정은수`, 제목 `필터 테스트`, 내용 `너는 바보 멍청이야` → **등록** → 목록에서 **필터 테스트** 클릭
   > 욕설을 넣어 글을 쓰면, 백엔드가 Google Cloud Run 함수를 호출해서 욕설을 별표로 가린 뒤 저장합니다.
2. 탭 ⑥ → `Cmd + R` 새로고침 → 맨 아래 `filter: filtered=True` 줄을 가리킴
   > Cloud Run 로그를 보면 방금 백엔드가 함수를 호출했고, 필터링됐다는 기록이 남아 있습니다.

### ④ k8s·DB 상태 (2:10–2:50) — 터미널

1. `clear` → **[명령 2]**
   > frontend와 backend가 각각 Pod 2개씩 Running이고, 서비스는 frontend만 NodePort로 외부에 열려 있습니다. postgres는 PVC에 데이터를 저장해서 Pod가 재시작돼도 글이 유지됩니다.
2. **[명령 3]**
   > 방금 쓴 글이 실제 PostgreSQL에 저장돼 있고, 욕설은 가려진 채로 들어가 있습니다.

### ⑤ 모니터링 (2:50–3:30) — 탭 ⑤ Grafana

> Prometheus가 백엔드 Pod 두 개의 메트릭을 15초마다 수집하고, Grafana 대시보드로 보여줍니다.
> 위쪽은 실행 중인 백엔드 Pod 수, 누적 게시글 수, 필터링된 글 수, 5xx 오류율이고,
> 아래는 요청 처리량, 응답 시간, 작성·수정·삭제 추이, Pod별 메모리 사용량입니다. 방금 시연한 만큼 그래프가 올라간 것을 볼 수 있습니다.

### ⑥ CI/CD 결과 (3:30–4:30) — 탭 ③ → ④ → ②

1. 탭 ③ → `Cmd + R` → 맨 위 **제목 변경 …** 실행 클릭 (초록 체크 확인)
   > 처음에 push한 커밋으로 워크플로가 실행됐습니다. 백엔드와 프론트엔드 이미지를 빌드해 GitHub 컨테이너 레지스트리에 올리고, deploy 단계에서 매니페스트의 이미지 태그를 새 커밋으로 바꿔 다시 커밋합니다.
2. 탭 ④ → 위쪽 **REFRESH** 클릭 → frontend 아래에 새 Pod 가 생기는 것을 기다림 (10~30초)
   > ArgoCD는 이 매니페스트 변경을 감지해 클러스터에 자동 반영합니다. frontend에 새 ReplicaSet과 Pod가 생기면서 교체되는 것을 볼 수 있습니다.
3. 탭 ② → `Cmd + Shift + R` (강력 새로고침)
   > 게시판 제목이 방금 push한 시각으로 바뀌었습니다. 코드만 push했는데 빌드부터 배포까지 자동으로 이뤄졌습니다.

### ⑦ 마무리 (4:30–5:00)

> 정리하면, 프론트엔드와 백엔드를 분리한 게시판을 쿠버네티스에 배포하고, GitHub Actions와 ArgoCD로 CI/CD를, Prometheus와 Grafana로 모니터링을, Cloud Run으로 서버리스 욕설 필터를 구현했습니다. 감사합니다.

---

## E. 문제가 생기면

| 상황 | 대처 |
|---|---|
| [명령 1] 에서 `rejected` 오류 | `git pull --rebase` 후 `git push` 를 다시 실행 |
| [명령 1] 에서 `nothing to commit` | 같은 분에 두 번 실행한 것. 1분 뒤 다시 실행 |
| ⑥ 에서 빌드가 아직 진행 중 | "빌드가 진행 중이라 이전에 성공한 실행으로 설명드리겠습니다" → 이전 초록색 실행을 클릭해 설명 |
| ArgoCD 에 변화가 없음 | REFRESH 를 한 번 더 누르고 30초 대기. 터미널에서 [명령 4] 로 새 Pod(AGE 가 짧은 것) 확인 |
| 게시판 제목이 그대로 | `Cmd + Shift + R` 로 강력 새로고침 |
| Cloud Run 로그에 안 보임 | 로그는 몇 초 늦게 뜬다. 새로고침 후에도 없으면 게시판의 `**` 화면만 보여 준다 |
| ArgoCD/Grafana 페이지가 안 열림 | 터미널에서 `./scripts/demo-up.sh` 다시 실행 |
| 인터넷이 안 됨 | 게시판·k8s·모니터링은 그대로 시연. CI/CD 와 서버리스는 백업 영상으로 |
| 클러스터가 아예 안 뜸 | 백업 영상 재생 |

---

## F. 끝나면

포트포워딩과 잠자기 방지 끄기:
```bash
./scripts/demo-up.sh stop
```

성적이 나온 뒤 Cloud Run 비용을 완전히 없애려면 Google Cloud 콘솔 → Cloud Run → 서비스 → `board-filter` 체크 → **삭제**. 삭제해도 게시판은 필터 없이 계속 동작한다.
