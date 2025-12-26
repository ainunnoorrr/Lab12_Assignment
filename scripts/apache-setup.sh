#!/bin/bash
set -e

yum update -y
yum install -y httpd

systemctl enable httpd
systemctl start httpd

# IMDSv2 token
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)

PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-ipv4)

PUBLIC_DNS=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-hostname)

INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)

# Read instance Name tag via IMDS (requires instance_metadata_tags enabled in Terraform)
NAME_TAG=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/tags/instance/Name || true)

# Decide which backend server this is
BACKEND_SERVER="unknown"
STATUS="Primary"

if echo "$NAME_TAG" | grep -q "web-1"; then BACKEND_SERVER="web-1"; fi
if echo "$NAME_TAG" | grep -q "web-2"; then BACKEND_SERVER="web-2"; fi
if echo "$NAME_TAG" | grep -q "web-3"; then BACKEND_SERVER="web-3"; STATUS="Backup"; fi

# Set hostname to something readable
if [ "$BACKEND_SERVER" != "unknown" ]; then
  hostnamectl set-hostname "$BACKEND_SERVER"
fi

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Backend Web Server</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 40px; background: #0b1220; color: #e5e7eb; }
    .card { max-width: 820px; padding: 24px; border-radius: 12px; background: rgba(255,255,255,0.06); }
    h1 { margin: 0 0 14px 0; font-size: 22px; }
    .row { padding: 10px 12px; margin: 8px 0; border-radius: 8px; background: rgba(255,255,255,0.07); }
    .k { font-weight: 700; color: #93c5fd; display: inline-block; width: 170px; }
    .badge { display: inline-block; padding: 4px 10px; border-radius: 999px; background: rgba(34,197,94,0.2); color: #86efac; font-weight: 700; }
    .badge.backup { background: rgba(245,158,11,0.2); color: #fcd34d; }
  </style>
</head>
<body>
  <div class="card">
    <h1>Lab 12 - Backend Web Server</h1>

    <div class="row"><span class="k">Backend Server:</span> <b>$BACKEND_SERVER</b></div>
    <div class="row"><span class="k">Server Status:</span>
      <span class="badge $( [ "$STATUS" = "Backup" ] && echo "backup" )">$STATUS</span>
    </div>

    <div class="row"><span class="k">Hostname:</span> $(hostname)</div>
    <div class="row"><span class="k">Instance ID:</span> $INSTANCE_ID</div>
    <div class="row"><span class="k">Private IP:</span> $PRIVATE_IP</div>
    <div class="row"><span class="k">Public IP:</span> $PUBLIC_IP</div>
    <div class="row"><span class="k">Public DNS:</span> $PUBLIC_DNS</div>
    <div class="row"><span class="k">Deployed At:</span> $(date)</div>

    <div class="row"><span class="k">Message:</span> This page is served by <b>$BACKEND_SERVER</b>.</div>
  </div>
</body>
</html>
EOF

chmod 644 /var/www/html/index.html
echo "Apache backend setup complete."
