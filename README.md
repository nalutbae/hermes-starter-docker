# hermes-starter (Docker)

Hermes Agent + 실전 스타터 설정(역할별 프로필 11개, 한국어 기본, skills 72개)을
그대로 담은 이미지입니다. **비밀값은 이미지에 없습니다.** 키는 런타임에 주입하세요.

> 처음 쓰시나요? Docker에 익숙하지 않아도 따라 할 수 있는 한국어 설명서는
> **[USAGE.md](./USAGE.md)** 를 보세요.

## 이미지

```
docker pull nalutbae/hermes-starter:latest
```

(아직 미푸시 상태라면 아래 "빌드/푸시" 참고)

## 빠른 시작

### 1) 대화형 실행 (가장 간단)

```bash
docker run -it --rm \
  -e OPENROUTER_API_KEY=sk-or-... \
  -v hermes-data:/opt/data \
  nalutbae/hermes-starter
```

- 첫 실행 시 `/opt/data`(HERMES_HOME)에 스타터 설정(config.yaml, SOUL.md, profiles/, skills/ 등)이 자동 시드됩니다.
- 이후 실행부터는 기존 데이터를 그대로 씁니다.
- `-e`로 넘긴 환경변수가 비어 있어도 컨테이너는 뜨며, 키가 없으면 해당 기능만 동작하지 않습니다.

### 2) .env 파일로 키 관리 (권장)

```bash
cp .env.example .env   # hermes-starter 번들 안의 예시를 복사하거나 직접 작성
docker run -it --rm \
  -v $PWD/.env:/opt/data/.env:ro \
  -v hermes-data:/opt/data \
  nalutbae/hermes-starter
```

필요한 키 예시: `OPENROUTER_API_KEY` / `OLLAMA_API_KEY`(기본 Ollama Cloud 모델) / `TELEGRAM_BOT_TOKEN` / `TELEGRAM_ALLOWED_USERS` / `TELEGRAM_HOME_CHANNEL`

> `.env`를 이미지에 넣지 마세요. 반드시 `-v` 마운트 또는 `-e`로만 주입하세요.

### 3) Telegram 게이트웨이로 상시 실행

```bash
docker run -d --name hermes-starter --restart unless-stopped \
  -e TELEGRAM_BOT_TOKEN=... \
  -e TELEGRAM_ALLOWED_USERS=123456789 \
  -e TELEGRAM_HOME_CHANNEL=123456789 \
  -e OPENROUTER_API_KEY=... \
  -v hermes-data:/opt/data \
  nalutbae/hermes-starter
docker logs -f hermes-starter
```

### 4) 설정 커스터마이즈

호스트에서 마운트한 볼륨의 `config.yaml`을 직접 편집하거나:

```bash
docker run -it --rm -v hermes-data:/opt/data nalutbae/hermes-starter config set model.default deepseek-v4-pro
```

### 5) 프로필 사용

컨테이너 안 `~/.hermes/profiles/`에 `cto`, `senior-engineer` 등 11개 역할 프로필이 들어 있습니다.
Hermes CLI 문법에 따라 `--profile <name>` 등으로 선택해 사용하세요.

## 내장 구성

- 기반: `nousresearch/hermes-agent` (Debian + s6-overlay, Hermes 공식 이미지)
- `/opt/hermes-starter/home/` → 최초 실행 시 `/opt/data/`로 시드
  - `config.yaml` (모델: ollama-cloud/inkling-2-small 기본, 본인 키/모델로 교체 가능)
  - `SOUL.md` (CEO-orchestrator 페르소나), `skills/`, `profiles/`, `memories/`(빈 템플릿)
- 시크릿·토큰·개인 메모리는 이미지에 없음

## 소스에서 빌드

```bash
cd hermes-starter-docker
docker build -t hermes-starter:latest .
```

`hermes-starter/`는 부모 디렉터리의 `hermes-starter` 번들의 사본입니다. 원본을 수정했다면:
`rsync -a --delete ../hermes-starter/ ./hermes-starter/` 후 다시 빌드하세요.

## Push (메인테이너)

```bash
docker login
docker tag hermes-starter:latest nalutbae/hermes-starter:latest
docker push nalutbae/hermes-starter:latest
```

## 동작 확인

```bash
docker run --rm hermes-starter hermes --version
docker run --rm hermes-starter sh -c 'ls /opt/data && cat /opt/data/config.yaml | head'  # entrypoint 경유 시드 확인은 -it 로
```
