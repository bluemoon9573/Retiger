#!/bin/bash

echo "=== SNMP Version Check ==="

# net-snmp 패키지 버전 확인
if command -v snmpd &>/dev/null; then
    echo "[snmpd 버전]"
    snmpd --version 2>&1 | head -5
else
    echo "[snmpd] 설치되지 않음"
fi

echo ""

# net-snmp 패키지 RPM 버전
echo "[RPM 패키지 버전]"
rpm -qa | grep -i "net-snmp" | sort

echo ""

# snmpd 서비스 상태
echo "[서비스 상태]"
systemctl status snmpd 2>/dev/null | grep -E "Active|Loaded" || \
service snmpd status 2>/dev/null | head -3

echo ""

# SNMP 설정 파일에서 버전 확인
CONF="/etc/snmp/snmpd.conf"
if [ -f "$CONF" ]; then
    echo "[snmpd.conf 에서 버전 관련 설정]"
    grep -E "^(rocommunity|rwcommunity|rouser|rwuser|com2sec|group|view|access)" "$CONF" 2>/dev/null | head -20
    # v3 설정 여부
    if grep -qE "^(rouser|rwuser|createUser)" "$CONF"; then
        echo ">> SNMPv3 설정 감지됨"
    fi
    if grep -qE "^(rocommunity|rwcommunity|com2sec)" "$CONF"; then
        echo ">> SNMPv1/v2c 설정 감지됨"
    fi
else
    echo "[snmpd.conf] 파일 없음: $CONF"
fi

echo ""
echo "=== 완료 ==="
