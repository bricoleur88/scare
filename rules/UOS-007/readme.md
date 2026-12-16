# UOS-007 (U-07) 불필요한 계정 제거

## Ubuntu 24.04 에서 lp / uucp / nuucp 를 삭제하지 않는 이유

- 세 계정은 `base-passwd` 가 관리하는 기본 시스템 계정입니다.
- `cups`, `hplip` 등의 패키지가 `dpkg-statoverride` 에 `lp` 를 등록해 두기 때문에,
  계정을 삭제하면 이후 `apt` / `dpkg` 작업이 "unknown system user 'lp' in statoverride file" 로 실패합니다.
- `lp` 를 삭제하면 `/var/cache/cups` 등 `lp` 소유 파일이 소유자 없는 파일이 되어 U-15 에서도 검출됩니다.

따라서 삭제 대신 다음 상태를 양호로 판단합니다.

- 로그인 쉘이 `/usr/sbin/nologin` (또는 `/bin/false`)
- 비밀번호가 잠김 상태 (`/etc/shadow` 2번째 필드가 `*` 또는 `!`)

## v1.0.0 으로 이미 계정을 삭제한 장비

계정을 되살리려면 다음을 실행합니다.

```bash
sudo update-passwd
```
