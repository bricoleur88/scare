# UOS-001 (U-01)

root 계정 원격 접속 제한

## 기준

- 출처: KISA Unix/Linux U-01
- 목적: 원격 접속 경로(Telnet/SSH)에서 root 직접 로그인을 차단

## 판단 기준

- `양호`
  - 원격 터미널 서비스를 사용하지 않음
  - 또는 사용 시 root 직접 로그인 차단
- `취약`
  - 원격 터미널 서비스에서 root 직접 로그인 허용

## Ubuntu 24.04 점검 방법

1. SSH root 직접 로그인 차단 여부 확인

```bash
grep -Ei '^[[:space:]]*PermitRootLogin[[:space:]]+' /etc/ssh/sshd_config
```

2. 결과 판단

```text
PermitRootLogin no
```

- `no` 이면 양호
- `yes`, `prohibit-password` 등 정책과 다르면 취약으로 판단

## 조치 방법 (Ubuntu 24.04)

1. `/etc/ssh/sshd_config` 설정

```bash
sudo sed -i 's/^[#[:space:]]*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
```

2. SSH 서비스 재시작

```bash
sudo systemctl restart ssh
```

3. 재점검

```bash
grep -Ei '^[[:space:]]*PermitRootLogin[[:space:]]+' /etc/ssh/sshd_config
```

## 참고

- KISA 2026 Unix/Linux U-01: https://lesstif.github.io/KISA-Infra-security-guide/01_unix/1_account_management/u-01/
