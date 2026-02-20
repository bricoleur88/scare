# LIS-002

- 패스워드 복잡성 설정
    - 계정과 유사하지 않은 8자 이상의 영문, 숫자, 특수문자의 조합으로 암호 설정 및 패스워드 복잡성 옵션 설정

## KISA 가이드

- 부적절한 패스워드 유형
    - 사전에 나오는 단어나 이들의 조합
    - 길이가 너무 짧거나, NULL(공백)인 패스워드
    - 키보드 자판의 일련의 나열 (예) abcd, qwert, etc 4. 사용자 계정 정보에서 유추 가능한 단어들
        - (예) 지역명, 부서명, 계정명, 사용자 이름의 이니셜, root, rootroot, root123, admin 등

```bash
~$ vi /etc/security/pwquality.conf
password requisite pam_cracklib.so try_first_pass retry=3 minlen=8 lcredit=-1 ucredit=-1 dcredit=-1 ocredit=-1
```

 권장 값   |          기능           |            설명
 :-------: | :---------------------: | :-------------------------:
lcredit=-1 |    최소 소문자 요구     |  소문자 최소 1자 이상 요구
ucredit=-1 |    최소 대문자 요구     |  최소 대문자 1자 이상 요구
dcredit=-1 |     최소 숫자 요구      |   최소 숫자 1자 이상 요구
ocredit=-1 |   최소 특수문자 요구    | 최소 특수문자 1자 이상 요구
 minlen=8  | 최소 패스워드 길이 설정 |    최소 8자리 이상 설정
 difok=N   |  기존 패스워드와 비교   |       기본값 10(50%))

