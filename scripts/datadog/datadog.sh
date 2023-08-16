#!/bin/bash
set -e

USEAST=us-east
USWEST=us-west
APSOUTHEAST=ap-southeast
AWS_INTERNAL_SERVICE_IP="169.254.169.254"

# comma separated list of extra tags to add. Prepend a comma to this value if you add any other tags
DD_EXTRA_TAGS=""
export DD_API_KEY=
DD_SITE="datadoghq.com" bash -c "$(curl -L https://s3.amazonaws.com/dd-agent/scripts/install_script_agent7.sh)"

# EC2 instance tags can be retrieved via metadata from inside the instance
# Enable tag retrieval on each instance: Select an instance, and then choose Actions -> Instance settings -> Allow tags in instance metadata.
NAME=$(curl -s http://$AWS_INTERNAL_SERVICE_IP/latest/meta-data/tags/instance/Name)
IFS_ENV=$(curl -s http://$AWS_INTERNAL_SERVICE_IP/latest/meta-data/tags/instance/ifsenvironment)
REGION=$(curl -s http://$AWS_INTERNAL_SERVICE_IP/latest/meta-data/placement/region)
SERVICE_NAME=""

# check region
case $REGION in
    
    *"$USEAST"*)
    SERVICE_NAME="US-EAST-TT-Web"
    ;;

    *"$USWEST"*)
    SERVICE_NAME="US-WEST-TT-Web"
    ;;

	*"$APSOUTHEAST"*)
    SERVICE_NAME="AP-SOUTHEAST-TT-Web"
    ;;

esac

# check deployment type
case $NAME in
    
    *"web"*)
    SERVICE_NAME=$SERVICE_NAME-Web
    ;;

    *"job"*)
    SERVICE_NAME=$SERVICE_NAME-Job
    ;;

    *"mobile"*)
    SERVICE_NAME=$SERVICE_NAME-Mobile
    ;;

esac

# check segment 
case "$NAME" in
    
    *"Segment A"*)
    SERVICE_NAME=$SERVICE_NAME-Seg-A
    ;;

    *"Segment B"*)
    SERVICE_NAME=$SERVICE_NAME-Seg-B
    ;;

esac


# append any extra tags
IFS_ENV=$IFS_ENV$DD_EXTRA_TAGS

# make the appropriate directories and add the conf.yaml
mkdir -p /etc/datadog-agent/conf.d/php.d

cp conf.template.yaml /etc/datadog-agent/conf.d/php.d/conf.yaml
cp datadog.yaml /etc/datadog-agent/datadog.yaml

sed -i "s/{{NAME}}/$SERVICE_NAME/" /etc/datadog-agent/conf.d/php.d/conf.yaml
sed -i "s/{{TAGS}}/$IFS_ENV/" /etc/datadog-agent/conf.d/php.d/conf.yaml

# Download and configure APM
curl -LO https://github.com/DataDog/dd-trace-php/releases/latest/download/datadog-setup.php

# Install APM+ASM with profiling (advanced tracing)
php datadog-setup.php --php-bin=all --enable-profiling

# Update PHP-FPM config file for APM
## /etc/php-fpm.d/www.conf
cat <<EOF >> /etc/php-fpm.d/www.conf
env[DD_SERVICE] = "${SERVICE_NAME}"
env[DD_ENV] = "${IFS_ENV}"
env[DD_VERSION] = '1.0.0.0'
env[DD_PROFILING_ENABLED] = 'true'
env[DD_LOGS_INJECTION] = 'true'
EOF

service datadog-agent restart
chkconfig datadog-agent on
