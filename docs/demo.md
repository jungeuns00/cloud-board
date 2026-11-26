# 시연 가이드

## 1. 서버리스 함수 배포 (Google Cloud Run, 한 번만)

콘솔 메뉴 이름은 시기에 따라 조금 다를 수 있다.

1. https://console.cloud.google.com 에서 프로젝트를 만들거나 고른다.
2. 왼쪽 메뉴 **Cloud Run** → **함수 작성**(Write a function).
   - 필요한 API(Cloud Run, Cloud Build, Artifact Registry)를 켜라고 하면 **사용 설정**을 누른다.
3. 설정
   - 서비스 이름: `board-filter`
   - 리전: `asia-northeast3 (서울)`
   - 런타임: Python 3.12 이상
   - 인증: **공개 액세스 허용**(인증되지 않은 호출 허용)
4. **만들기**를 누르면 코드 편집기가 열린다.
   - `main.py` 에 [serverless/gcp/main.py](../serverless/gcp/main.py) 내용을 붙여 넣는다.
   - `requirements.txt` 에 [serverless/gcp/requirements.txt](../serverless/gcp/requirements.txt) 내용을 붙여 넣는다.
   - **함수 진입점**: `filter_post`
   - **저장 및 재배포**
5. 화면 위쪽에 나오는 URL(`https://board-filter-....run.app`)을 복사한다.
6. 터미널에서 함수가 동작하는지 확인한다.

```bash
curl -s -X POST <복사한 URL> -H 'Content-Type: application/json' -d '{"title":"안녕 바보야","content":"테스트"}'
```

`{"content":"테스트","filtered":true,"title":"안녕 **야"}` 가 나오면 성공.

7. [k8s/kustomization.yaml](../k8s/kustomization.yaml) 의 `FILTER_URL=` 뒤에 URL 을 붙이고 push 한다.

```bash
git add k8s/kustomization.yaml && git commit -m "서버리스 필터 연결" && git push
```

ArgoCD 가 반영하면(최대 3분, ArgoCD 화면의 REFRESH 로 바로 반영 가능) 백엔드 Pod 가 자동으로 재시작되고 필터가 켜진다.

## 2. 녹화 전 준비

- Docker Desktop 을 켜고 1~2분 기다린다.
- 준비 스크립트를 실행한다. 포트포워딩을 켜고 ArgoCD 비밀번호를 출력한다.

```bash
./scripts/demo-up.sh
```

- 브라우저 탭을 미리 열어 둔다: 게시판, GitHub Actions, ArgoCD(cloud-board 앱), Grafana(Cloud Board 대시보드), Cloud Run 함수 로그.
- 터미널 글자 크기를 키운다(Cmd + `+`).
- CI/CD 시연에서 고칠 곳을 정해 둔다: [frontend/index.html](../frontend/index.html) 의 `<h1>Cloud Board</h1>`.
- 녹화: Cmd + Shift + 5 → "전체 화면 기록". CI 빌드를 기다리는 구간은 편집으로 자르면 된다.

## 3. 5분 시연 대본

| 시간 | 보여줄 것 | 할 일 / 말할 것 |
|---|---|---|
| 0:00–0:30 | 아키텍처 그림 (보고서 2장) | 프론트엔드·백엔드·DB 가 각각 별도 컨테이너와 Deployment 이고, Git push 로 배포되며, Prometheus 로 감시하고, 서버리스 함수로 욕설을 거른다고 소개 |
| 0:30–1:30 | 게시판 | 글 작성 → 목록에 표시 → 클릭해 상세 → 수정 → 삭제 |
| 1:30–2:10 | 터미널 | 아래 "k8s/DB 상태" 명령 실행. frontend·backend 가 2개씩 Running, postgres 는 PVC 에 데이터 저장, psql 로 방금 쓴 글이 DB 에 있음 |
| 2:10–3:30 | GitHub → ArgoCD → 게시판 | 제목을 `Cloud Board v2` 로 고쳐 push → Actions 실행(빌드·이미지 push·태그 커밋) → ArgoCD REFRESH → 새 ReplicaSet/Pod 로 교체되는 트리 → 게시판 새로고침하면 제목이 바뀜 |
| 3:30–4:15 | Grafana, Prometheus | Cloud Board 대시보드: 요청 수, 응답 시간, 작성/삭제 그래프, Pod 메모리. Prometheus Targets 에서 backend 2개 UP |
| 4:15–5:00 | 게시판 → Cloud Run 로그 → Grafana | "바보" 가 들어간 글 작성 → `**` 로 가려져 저장 → Cloud Run 로그에 `filter: filtered=True` → Grafana "필터링된 게시글" 숫자 증가 |

### k8s/DB 상태 명령

```bash
kubectl -n board get deploy,pod,svc,pvc
```

```bash
kubectl -n board exec postgres-0 -- psql -U board -d board -c 'select id, title, author, created_at from posts order by id;'
```

```bash
kubectl -n argocd get applications
```

### 여유가 있으면 (GitOps 자가 복구)

ArgoCD 화면에서 backend Deployment 의 replicas 를 1 로 바꾸거나 Pod 하나를 삭제하면, 잠시 뒤 Git 에 적힌 2개로 되돌아오는 것을 보여줄 수 있다.

## 4. 끝나면

```bash
./scripts/demo-up.sh stop
```

- 비용이 걱정되면 Cloud Run 콘솔에서 `board-filter` 를 삭제한다. 삭제하면 백엔드는 필터 없이 원문을 저장한다(게시판은 계속 동작).
