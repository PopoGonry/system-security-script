#!/bin/bash

echo "=================================================="
echo " 리눅스 서버 보안 진단 스크립트 (U-15, U-25)"
echo " 테스트 환경: Ubuntu Desktop 24.04 LTS"
echo "=================================================="

# 결과 저장을 위한 변수
RESULT_U15="[양호]"
RESULT_U25="[양호]"

# ------------------------------------------------
# U-15: 소유자가 존재하지 않는 파일 및 디렉터리 점검
# ------------------------------------------------
echo "[*] U-15 점검 진행 중..."

# 프로세스 실행 속도를 위해 시스템 가상 파일 시스템(/proc, /sys) 제외
U15_FILES=$(find / \( -path /proc -o -path /sys -o -path /run \) -prune -o -type f \( -nouser -o -nogroup \) -print 2>/dev/null)

if [ -n "$U15_FILES" ]; then
    RESULT_U15="[취약]"
    echo "  -> 소유자(UID) 또는 그룹(GID)이 없는 파일이 발견되었습니다."
    # 발견된 파일 중 최대 3개만 샘플로 출력
    echo "$U15_FILES" | head -n 3 | sed 's/^/     - /'
    echo "     (외 다수 파일 존재...)"
else
    echo "  -> 소유자가 없는 파일이 없습니다."
fi

# ------------------------------------------------
# U-25: World Writable 파일 점검
# ------------------------------------------------
echo "[*] U-25 점검 진행 중..."

# /tmp, /var/tmp 등 기본적으로 World Writable이 필요한 디렉터리는 제외하고 점검
U25_FILES=$(find / \( -path /proc -o -path /sys -o -path /run -o -path /tmp -o -path /var/tmp \) -prune -o -type f -perm -0002 -print 2>/dev/null)

if [ -n "$U25_FILES" ]; then
    RESULT_U25="[취약]"
    echo "  -> 누구나 수정 가능한(World Writable) 파일이 발견되었습니다."
    echo "$U25_FILES" | head -n 3 | sed 's/^/     - /'
    echo "     (외 다수 파일 존재...)"
else
    echo "  -> 불필요한 World Writable 파일이 없습니다."
fi

echo "=================================================="
echo " 진단 결과 요약"
echo "=================================================="
echo " U-15 (소유자 없는 파일)      : $RESULT_U15"
echo " U-25 (World Writable 파일)   : $RESULT_U25"
echo "=================================================="