#!/bin/bash
set -euo pipefail

REGION="${AWS_DEFAULT_REGION:-eu-west-3}"
SG_ID=$(cat sg_id.txt)

echo "Vérification des règles du Security Group $SG_ID..."
aws ec2 describe-security-groups \
  --group-ids "$SG_ID" \
  --region "$REGION" \
  --output json | tee sg-verification-report.json

echo "Vérification qu'aucune règle 0.0.0.0/0 n'est présente..."
OPEN_RULES=$(jq '[.SecurityGroups[].IpPermissions[].IpRanges[]? | select(.CidrIp=="0.0.0.0/0")] | length' sg-verification-report.json)

if [ "$OPEN_RULES" -gt 0 ]; then
  echo "ALERTE : $OPEN_RULES règle(s) ouverte(s) à 0.0.0.0/0 détectée(s) !"
  exit 1
else
  echo "OK : aucune règle ouverte à 0.0.0.0/0."
fi
