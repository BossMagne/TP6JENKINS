#!/bin/bash
set -euo pipefail

REGION="${AWS_DEFAULT_REGION:-eu-west-3}"
VPC_ID="$1"
SOURCE_CIDR="$2"
PORT="$3"
OWNER="$4"
EXPIRY_DATE="$5"

SG_NAME="training-sg-$(date +%Y%m%d%H%M%S)"

echo "Création du Security Group : $SG_NAME dans le VPC $VPC_ID"

SG_ID=$(aws ec2 create-security-group \
  --group-name "$SG_NAME" \
  --description "TP Jenkins AWS - labo reseau" \
  --vpc-id "$VPC_ID" \
  --region "$REGION" \
  --query 'GroupId' --output text)

echo "Security Group créé : $SG_ID"
echo "$SG_ID" > sg_id.txt

echo "Application des tags obligatoires..."
aws ec2 create-tags \
  --resources "$SG_ID" \
  --tags \
    Key=Owner,Value="$OWNER" \
    Key=Course,Value="IPSSI-Mastere-Cybersecurite" \
    Key=Environment,Value="lab" \
    Key=ExpiryDate,Value="$EXPIRY_DATE" \
  --region "$REGION"

echo "Ajout de la règle entrante limitée..."
aws ec2 authorize-security-group-ingress \
  --group-id "$SG_ID" \
  --protocol tcp \
  --port "$PORT" \
  --cidr "$SOURCE_CIDR" \
  --region "$REGION"

echo "Security Group configuré avec succès : $SG_ID"
