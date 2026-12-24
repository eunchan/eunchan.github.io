.PHONY: help setup zola build serve deploy clean media-push media-pull media-pull-dry media-status sync-media-push sync-media-pull build-prod

ZOLA_PATH = ./tools/zola
ZOLA_TARGET = release
ZOLA_LOCAL = ${ZOLA_PATH}/target/${ZOLA_TARGET}/zola
ZOLA = $(shell if [ -x "${ZOLA_LOCAL}" ]; then echo "${ZOLA_LOCAL}"; else command -v zola 2>/dev/null || echo "${ZOLA_LOCAL}"; fi)

# 원본 사진 폴더 경로 (해당 경로가 존재하는 컴퓨터에서만 static/media/raw 심볼릭 링크 유지)
RAW_MEDIA_DIR ?= $(HOME)/Pictures/eunchan.kim

help:
	@echo "사용 가능한 명령어:"
	@echo "  make setup                         # 새 컴퓨터 초기 세팅 (zola 빌드 + GCS 미디어 다운로드)"
	@echo "  make media-pull                    # GCS -> 로컬(static/media, content) 전체 미디어 다운로드"
	@echo "  make media-pull DRY_RUN=1          # 다운로드될 파일 미리보기 (dry-run)"
	@echo "  make media-pull SUBPATH=blog/2026  # static/media 내 특정 하위 폴더만 다운로드"
	@echo "  make media-push                    # 로컬 -> GCS 미디어 업로드"
	@echo "  make media-status                  # 로컬과 GCS 간 차이 미리보기 (push/pull)"
	@echo "  make zola                          # 커스텀 Zola 클론 및 빌드"
	@echo "  make serve                         # 로컬 개발 서버 실행"
	@echo "  make build / build-prod            # 로컬 빌드 / 프로덕션 빌드(CDN URL 치환)"
	@echo "  make deploy                        # 미디어 업로드 + 배포"

# 새 컴퓨터에서 clone 후 바로 글 작성할 수 있도록 초기 세팅
setup: zola media-pull

zola:
	@if [ ! -d "${ZOLA_PATH}" ]; then \
		git clone --depth 1 --branch custom https://github.com/eunchan/zola.git ${ZOLA_PATH}; \
	fi
	cargo build --${ZOLA_TARGET} --manifest-path ${ZOLA_PATH}/Cargo.toml

build:
	${ZOLA} build

serve:
	${ZOLA} serve --interface 0.0.0.0

# 미디어 GCS 동기화 (로컬 -> GCS)
# raw 심볼릭 링크가 있으면 잠시 해제 후 동기화하고, RAW_MEDIA_DIR이 존재하는 머신에서만 복구
media-push:
	@restore_raw() { \
		if [ -d "$(RAW_MEDIA_DIR)" ] && [ -d static/media ] && [ ! -e static/media/raw ]; then \
			ln -s "$(RAW_MEDIA_DIR)" "$(CURDIR)/static/media/raw"; \
		fi; \
	}; \
	trap restore_raw EXIT; \
	if [ -L static/media/raw ]; then rm -f static/media/raw; fi; \
	python3 tools/sync-media.py push $(if $(DRY_RUN),--dry-run,) $(if $(SUBPATH),--path "$(SUBPATH)",)

# 미디어 복구 / 내려받기 (GCS -> 로컬: static/media 및 content 내 이미지)
# 새 컴퓨터에서 clone 후 실행하거나 로컬 이미지 분실 시 복구
media-pull:
	@restore_raw() { \
		if [ -d "$(RAW_MEDIA_DIR)" ] && [ -d static/media ] && [ ! -e static/media/raw ]; then \
			ln -s "$(RAW_MEDIA_DIR)" "$(CURDIR)/static/media/raw"; \
		fi; \
	}; \
	trap restore_raw EXIT; \
	if [ -L static/media/raw ]; then rm -f static/media/raw; fi; \
	python3 tools/sync-media.py pull $(if $(DRY_RUN),--dry-run,) $(if $(SUBPATH),--path "$(SUBPATH)",)

media-pull-dry:
	@$(MAKE) media-pull DRY_RUN=1

media-status:
	@restore_raw() { \
		if [ -d "$(RAW_MEDIA_DIR)" ] && [ -d static/media ] && [ ! -e static/media/raw ]; then \
			ln -s "$(RAW_MEDIA_DIR)" "$(CURDIR)/static/media/raw"; \
		fi; \
	}; \
	trap restore_raw EXIT; \
	if [ -L static/media/raw ]; then rm -f static/media/raw; fi; \
	python3 tools/sync-media.py status $(if $(SUBPATH),--path "$(SUBPATH)",)

sync-media-push: media-push
sync-media-pull: media-pull

# 배포용 프로덕션 빌드 (Zola 빌드 후 URL 치환 및 에셋 최적화)
build-prod: build
	@python3 tools/rewrite-media-urls.py

deploy: media-push
	@if [ "$$(jj --no-pager log -r '@' --no-graph -T 'empty')" != "true" ]; then \
		echo "❌ Error: 작업 복사본(@)에 커밋되지 않은 변경사항이 있습니다. 커밋 후 실행하세요." >&2; \
		exit 1; \
	fi
	@jj --no-pager git fetch
	@if [ -n "$$(jj --no-pager log -r 'main@origin ~ ::@-' --no-graph -T 'commit_id')" ]; then \
		echo "❌ Error: main@origin에서 forward integration이 불가능합니다. (원격이 앞서있거나 분기됨). rebase 하세요." >&2; \
		exit 1; \
	fi
	@if [ -n "$$(jj --no-pager log -r 'conflicts() & @-' --no-graph -T 'commit_id')" ]; then \
		echo "❌ Error: 배포할 커밋(@-)에 해결되지 않은 충돌(conflicts)이 있습니다." >&2; \
		exit 1; \
	fi
	@echo "✅ Pre-check 통과: main 북마크 이동 및 푸시를 진행합니다."
	jj bookmark set -r @- main && jj git push -b main

clean:
	rm -rf public
