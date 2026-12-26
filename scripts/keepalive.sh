#!/usr/bin/env bash
set -euo pipefail

# Supabase 무료 플랜 7일 미사용 자동 일시중지 방지용 경량 핑 스크립트
SUPABASE_URL="${SUPABASE_URL:-https://hhphzqqjkgxlmkthlwqa.supabase.co}"
SUPABASE_KEY="${SUPABASE_KEY:-sb_publishable_OTpC6n25L146ooeHZuzuPA_lCyOSjhM}"
NOW_ISO="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

echo "[1/3] trip_plans 읽기 확인..."
curl -fsS \
  -H "apikey: ${SUPABASE_KEY}" \
  -H "Authorization: Bearer ${SUPABASE_KEY}" \
  "${SUPABASE_URL}/rest/v1/trip_plans?select=id,updated_at&id=eq.fukuoka-2027-main" \
  > /dev/null

echo "[2/3] keep_alive 기록 갱신 (${NOW_ISO})..."
curl -fsS -X POST \
  -H "apikey: ${SUPABASE_KEY}" \
  -H "Authorization: Bearer ${SUPABASE_KEY}" \
  -H "Content-Type: application/json" \
  -H "Prefer: resolution=merge-duplicates" \
  -d "{\"id\":1,\"pinged_at\":\"${NOW_ISO}\"}" \
  "${SUPABASE_URL}/rest/v1/keep_alive" \
  > /dev/null

echo "[3/3] keep_alive 최종 조회..."
RESULT="$(curl -fsS \
  -H "apikey: ${SUPABASE_KEY}" \
  -H "Authorization: Bearer ${SUPABASE_KEY}" \
  "${SUPABASE_URL}/rest/v1/keep_alive?select=id,pinged_at&id=eq.1")"

echo "OK: ${RESULT}"
