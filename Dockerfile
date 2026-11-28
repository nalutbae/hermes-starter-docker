# syntax=docker/dockerfile:1
# hermes-starter — Hermes Agent + 실전 스타터 설정 (한국어 문서/한국어 입력 친화)
# 기반: NousResearch 공식 이미지 (multi-arch amd64/arm64)
FROM nousresearch/hermes-agent:latest

# 비밀값은 이미지에 넣지 않는다. 스타터(홈 디렉터리)만 복사한다.
COPY hermes-starter/ /opt/hermes-starter/
RUN chmod -R a+rX /opt/hermes-starter

COPY docker-entrypoint.sh /usr/local/bin/hermes-starter-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/hermes-starter-entrypoint.sh"]
CMD []
