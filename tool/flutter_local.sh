#!/usr/bin/env bash
#
# `flutter`를 그대로 부르되 dart_defines.local.json 을 --dart-define-from-file 로 넘긴다.
# 파일이 없으면 비공개 저장소에서 받아 온다 (tool/build_secrets.sh). 받지 못하면 값 없이 빌드한다.
# 이 파일은 git에 올라가지 않는다 (.gitignore). 견본: dart_defines.local.example.json
# 여러 앱이 이 스크립트를 똑같이 쓴다.
#
#   tool/flutter_local.sh run -d macos
#   tool/flutter_local.sh build windows --release
#   tool/flutter_local.sh test
#
# run / build / test / drive 에만 값을 붙이고, 나머지 하위 명령은 그대로 넘긴다.
# FLUTTER_LOCAL_DRY_RUN=1 이면 실행하지 않고 명령만 출력한다.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEFINES=dart_defines.local.json
cd "$ROOT"

args=("$@")
case "${1:-}" in
  run | build | test | drive)
    bash tool/build_secrets.sh pull --missing || true
    if [ -f "$DEFINES" ]; then
      keys="$(grep -oE '"[A-Za-z0-9_]+"[[:space:]]*:' "$DEFINES" | tr -d '": \t\r' | paste -sd, - || true)"
      echo "[flutter_local] using $DEFINES ($keys)" >&2
      args+=("--dart-define-from-file=$DEFINES")
    else
      echo "[flutter_local] no $DEFINES — building without local values." >&2
    fi
    ;;
esac

if [ "${FLUTTER_LOCAL_DRY_RUN:-}" = "1" ]; then
  echo flutter "${args[@]}"
else
  exec flutter "${args[@]}"
fi
