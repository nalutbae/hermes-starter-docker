# hermes-starter 사용 설명서 (Docker 이미지)

어려운 설치 없이, Docker 명령어 몇 줄이면 **내 컴퓨터에서 Hermes Agent(AI 비서)** 를
바로 실행할 수 있습니다. 이 문서는 Docker를 처음 써 보는 분을 기준으로 설명합니다.

- 이미지: `nalutbae/hermes-starter`
- 내용물: Hermes Agent + 미리 설정된 AI 어시스턴트 프로필 11개 (CEO 오케스트레이터, 개발 리드, 마케터 등)
- 비밀번호나 API 키는 **이미지 안에 들어 있지 않습니다.** 키는 본인 컴퓨터에서만 관리합니다.

---

## 1. 준비물

| 필요한 것 | 설명 | 어디서 받나 |
|---|---|---|
| Docker Desktop | 프로그램을 격리된 상자(컨테이너)에서 실행해 주는 프로그램 | https://www.docker.com/products/docker-desktop/ |
| AI API 키 | AI 모델을 호출하기 위한 열쇠 (유료 사용량 과금) | 아래 "4단계" 참고 |

Mac(Apple Silicon / Intel), Windows, Linux 모두 가능합니다.

### 1-1. Docker Desktop 설치

1. 위 링크에서 본인 OS에 맞는 Docker Desktop을 내려받아 설치합니다.
2. 설치 후 **Docker Desktop을 실행**하고, 고래 아이콘이 초록색(실행 중)이 될 때까지 기다립니다.
3. 터미널(Windows는 PowerShell)을 열고 아래를 입력해 확인합니다. `Docker version ...` 이 보이면 준비 완료입니다.

```bash
docker --version
```

> 처음에는 이미지(약 4.5GB)를 내려받아야 해서 첫 실행이 느릴 수 있습니다.

---

## 2. 이미지 받기

```bash
docker pull nalutbae/hermes-starter
```

---

## 3. 내 데이터 폴더 만들기

대화 기록과 설정을 보관할 폴더를 하나 만듭니다. (이름은 자유)

**Mac / Linux**

```bash
mkdir -p ~/hermes-data
```

**Windows (PowerShell)**

```powershell
mkdir $HOME\hermes-data
```

---

## 4. API 키 발급하고 .env 파일 만들기

Hermes는 AI 모델을 호출해서 동작합니다. 모델을 쓰려면 API 키가 필요합니다.

가장 간단한 방법은 **Ollama Cloud**(기본 설정)를 쓰는 것입니다.

1. https://ollama.com 에 가입합니다.
2. 설정 페이지에서 API 키를 발급받습니다.
3. 3단계에서 만든 폴더(`~/hermes-data`) 안에 `.env`라는 파일을 만들고, 아래 한 줄을 적습니다.

```
OLLAMA_API_KEY=발급받은_키를_여기에_붙여넣기
```

**다른 키를 쓰고 싶다면?** (예: OpenRouter) — `.env`에 원하는 키를 넣고,
컨테이너 안의 설정 파일(`/opt/data/config.yaml`)의 `model` 항목을 함께 바꿔 주세요. (아래 7. 문제 해결 참고)

> `.env` 파일은 **절대 다른 사람에게 보내거나 인터넷에 올리지 마세요.** 이 파일이 곧 여러분의 비밀번호입니다.

---

## 5. 실행하기

### Mac / Linux

```bash
docker run -it --rm \
  -v ~/hermes-data:/opt/data \
  nalutbae/hermes-starter
```

### Windows (PowerShell)

```powershell
docker run -it --rm `
  -v $HOME\hermes-data:/opt/data `
  nalutbae/hermes-starter
```

- 첫 실행 때 `[hermes-starter] Seeding ...` 메시지가 보이면 정상입니다(초기 설정을 자동으로 설치하는 중입니다).
- 잠시 후 대화창(터미널 화면)이 열립니다. 한국어로 아무거나 물어보세요.
  - 예: `다음 주 회의 준비를 도와줘`

**종료 방법:** 대화창에서 `Ctrl + C`를 누르면 종료됩니다. 다시 실행하면 같은 명령을 그대로 쓰면 되고, 기록은 `~/hermes-data`에 남아 이어집니다.

### 한 줄 요약

> `-v 폴더:/opt/data` = 내 컴퓨터의 `폴더`를 컨테이너의 `/opt/data`와 연결합니다.
> 이 연결 덕분에 컨테이너를 지워도 대화 기록과 설정이 남습니다.

---

## 6. 자주 하는 일

### 텔레그램으로 쓰기 (선택)

텔레그램 봇을 만들고 `.env`에 아래를 채워 넣으면 컨테이너가 봇으로 동작합니다.

```
TELEGRAM_BOT_TOKEN=봇토큰
TELEGRAM_ALLOWED_USERS=본인_텔레그램_숫자ID
TELEGRAM_HOME_CHANNEL=본인_텔레그램_숫자ID
```

텔레그램 봇 토큰은 텔레그램에서 `@BotFather`에게 발급받습니다.

### 백그라운드에서 계속 실행하기 (서버/상시 실행용)

```bash
docker run -d --name hermes --restart unless-stopped \
  -v ~/hermes-data:/opt/data \
  nalutbae/hermes-starter

docker logs -f hermes      # 로그 보기
docker stop hermes         # 중지
docker rm hermes           # 삭제 (기록은 ~/hermes-data에 남음)
```

### 설정(모델 등) 바꾸기

`~/hermes-data/config.yaml`을 메모장으로 열어 수정하면 다음 실행부터 반영됩니다.

### 최신 버전으로 업데이트

```bash
docker pull nalutbae/hermes-starter
```

---

## 7. 문제 해결

| 증상 | 원인/해결 |
|---|---|
| `docker: command not found` | Docker Desktop이 설치 안 됐거나 실행 중이 아닙니다. Docker Desktop을 켜고 초록색이 될 때까지 기다리세요. |
| 첫 실행이 너무 느림 | 이미지(약 4.5GB)를 내려받는 중입니다. 인터넷 속도에 따라 수~수십 분 걸릴 수 있습니다. |
| `unauthorized` / `model` 관련 오류 | `.env`에 `OLLAMA_API_KEY`가 올바르게 들어갔는지 확인하세요. 키 앞뒤 공백도 빼세요. |
| 대화는 되는데 답변이 이상해요 | 기본 모델은 `inkling-2-small`입니다. `config.yaml`의 `model` 항목을 다른 모델로 바꿔 보세요. |
| `permission denied` 계열 | `~/hermes-data` 폴더의 권한 문제입니다. `chmod -R u+rwX ~/hermes-data` 실행 후 다시 시도하세요. |
| 완전히 초기화하고 싶어요 | 컨테이너를 지운 뒤 `~/hermes-data` 폴더를 삭제하고(주의: 대화 기록 전부 삭제) 다시 실행하면 처음 상태로 시작합니다. |

---

## 8. 보안·개인정보 안내

- 이 이미지에는 API 키·비밀번호·개인 정보가 **들어 있지 않습니다.**
- 여러분의 대화 기록과 API 키는 오직 `~/hermes-data` 폴더(내 컴퓨터)에만 저장됩니다.
- 이 폴더를 다른 사람과 공유하거나 인터넷에 올리지 마세요.
- 회사/공용 PC에서는 사용 후 `~/hermes-data`를 삭제하는 것을 권장합니다.

---

## 9. 자주 묻는 질문

**Q. 무료인가요?**
이미지는 무료입니다. 다만 AI 모델 호출 비용(Ollama Cloud/OpenRouter 사용량)은 각 서비스의 요금 정책을 따릅니다.

**Q. 오프라인에서도 되나요?**
아니요. AI 모델 호출을 위해 인터넷 연결과 API 키가 필요합니다.

**Q. 프로그램이 내 파일을 몰래 변경하나요?**
Hermes는 도구(파일 읽기/쓰기 등)를 쓸 수 있지만, 기본적으로 컨테이너 안과 마운트한 `~/hermes-data` 범위에서만 동작합니다. 호스트 전체 디스크에는 접근하지 않습니다.

**Q. 문제가 생기면 어디에 문의하나요?**
이미지 공개 페이지(Docker Hub `nalutbae/hermes-starter`)의 이슈/문의 채널을 이용하세요.
