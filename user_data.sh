#!/bin/bash
yum update -y
yum install -y httpd

TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s \
  http://169.254.169.254/latest/meta-data/instance-id)

AZ=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s \
  http://169.254.169.254/latest/meta-data/placement/availability-zone)

HOSTNAME=$(hostname)

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
  <title>Self-Healing Demo</title>
</head>
<body>
  <h1>Self-Healing AWS Demo</h1>
  <p>If one server fails, Auto Scaling should replace it.</p>
  <ul>
    <li><strong>Instance ID:</strong> $INSTANCE_ID</li>
    <li><strong>Availability Zone:</strong> $AZ</li>
    <li><strong>Hostname:</strong> $HOSTNAME</li>
  </ul>
</body>
</html>
EOF

systemctl enable httpd
systemctl start httpd