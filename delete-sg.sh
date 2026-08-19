#!/bin/bash
set -euo pipefail

REGION="${AWS_DEFAULT_REGION:-eu-west-3}"
SG_ID=$(cat sg_id.txt)

echo "Suppression du Security Group de test : $SG_ID"
aws ec2 delete-security-group \
  --group-id "$SG_ID" \
  --region "$REGION"

echo "Security Group $SG_ID supprimé avec succès."
rm -f sg_id.txt
