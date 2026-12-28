## 설치 / Install

| OS | 받을 파일 / File |
|---|---|
| macOS (26.0 이상, Apple Silicon) | `*-macos-arm64.dmg` — 열어서 앱을 Applications로 끌어다 놓으세요 |
| Windows 10/11 (x64) | `*-windows-x64-setup.exe` |
| Linux (x64) | `*-linux-x64.tar.gz` — 압축을 풀고 `./install.sh`를 실행하세요 (`--remove`로 제거) |
| Android 7.0 이상 (64비트) | `*-android-arm64.apk` — 폰에서 열어 설치하세요 ("이 출처의 앱 설치" 허용 필요) |

**Windows**: 설치 프로그램에 아직 코드 서명이 없어서 SmartScreen이 "Windows의 PC 보호" 창을 띄웁니다. **추가 정보 → 실행**을 누르면 설치가 진행됩니다.
The installer isn't code-signed yet, so SmartScreen shows "Windows protected your PC" — choose **More info → Run anyway**.

**Linux**: OpenSSL 3(`libssl3`)과 비밀 저장소(`libsecret-1-0` + gnome-keyring 등)가 필요합니다. / Requires OpenSSL 3 (`libssl3`) and a secret service (`libsecret-1-0` + e.g. gnome-keyring).

받은 파일은 `SHA256SUMS.txt`로 확인할 수 있습니다: `shasum -a 256 -c SHA256SUMS.txt --ignore-missing`

---
