#!/bin/bash

###########################################################
# Next.js VPS Production Setup
# Ubuntu 22.04+
#
# Production-ready deployment automation for:
# - Next.js
# - PM2
# - Nginx
# - SSL (Certbot)
# - GitLab CI/CD
#
# Author: Faisal Alhaj
# Version: 1.0.0
###########################################################

set -e

############################
# VARIABLES
############################

# Application name used by PM2 and app directory
APP_NAME="your-app-name"

# Domain name
DOMAIN="example.com"

# SSL email
EMAIL="admin@example.com"

# Application port
APP_PORT=3000

# Linux deploy user
DEPLOY_USER="deploy"

# Git repository SSH URL
REPO_URL="git@gitlab.com:username/project.git"

# Deployment branch
BRANCH="main"

############################
# COLORS
############################

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

############################
# ROOT CHECK
############################

if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}Please run as root${NC}"
  exit 1
fi

echo -e "${GREEN}🚀 Starting Next.js Production Setup...${NC}"

############################
# UPDATE SYSTEM
############################

echo -e "${GREEN}Updating system...${NC}"

apt update

############################
# INSTALL PACKAGES
############################

echo -e "${GREEN}Installing packages...${NC}"

apt install -y \
certbot \
python3-certbot-nginx \
build-essential

############################
# INSTALL NODE.JS + PM2
############################

echo -e "${GREEN}Installing Node.js & PM2...${NC}"

su - $DEPLOY_USER -c "
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash

export NVM_DIR=\"\$HOME/.nvm\"

[ -s \"\$NVM_DIR/nvm.sh\" ] && \. \"\$NVM_DIR/nvm.sh\"

nvm install --lts

nvm use --lts

npm install -g pm2
"

############################
# SSH FOR GITLAB
############################

echo -e "${GREEN}Configuring SSH for GitLab...${NC}"

mkdir -p /home/$DEPLOY_USER/.ssh

chmod 700 /home/$DEPLOY_USER/.ssh

grep -q "gitlab.com" /home/$DEPLOY_USER/.ssh/known_hosts || \
ssh-keyscan -H gitlab.com >> /home/$DEPLOY_USER/.ssh/known_hosts 2>/dev/null

############################
# GENERATE SSH KEY
############################

echo -e "${GREEN}Generating SSH key...${NC}"

if [ ! -f "/home/$DEPLOY_USER/.ssh/id_rsa" ]; then

su - $DEPLOY_USER -c "
ssh-keygen -t rsa -b 4096 -C \"$DEPLOY_USER@$(hostname)\" -f ~/.ssh/id_rsa -N ''
"

fi

echo ""
echo "======================================="
echo "ADD THIS SSH KEY TO GITLAB:"
echo "======================================="

cat /home/$DEPLOY_USER/.ssh/id_rsa.pub

echo ""
read -p "Press ENTER after adding SSH key to GitLab..."

############################
# TEST SSH CONNECTION
############################

echo -e "${GREEN}Testing GitLab SSH connection...${NC}"

su - $DEPLOY_USER -c "
ssh -T git@gitlab.com || true
"

############################
# CREATE APP DIRECTORY
############################

echo -e "${GREEN}Creating app directory...${NC}"

mkdir -p /var/www/$APP_NAME

chown -R $DEPLOY_USER:$DEPLOY_USER /var/www/$APP_NAME

############################
# CLONE PROJECT
############################

echo -e "${GREEN}Cloning project...${NC}"

if [ ! -d "/var/www/$APP_NAME/.git" ]; then

su - $DEPLOY_USER -c "
git clone -b $BRANCH $REPO_URL /var/www/$APP_NAME
"

else
    echo "Project already exists"
fi

############################
# INSTALL DEPENDENCIES
############################

echo -e "${GREEN}Installing dependencies...${NC}"

su - $DEPLOY_USER -c "
export NVM_DIR=\"\$HOME/.nvm\"

[ -s \"\$NVM_DIR/nvm.sh\" ] && \. \"\$NVM_DIR/nvm.sh\"

nvm use --lts

cd /var/www/$APP_NAME

npm install --legacy-peer-deps
"

############################
# BUILD APPLICATION
############################

echo -e "${GREEN}Building Next.js app...${NC}"

su - $DEPLOY_USER -c "
export NVM_DIR=\"\$HOME/.nvm\"

[ -s \"\$NVM_DIR/nvm.sh\" ] && \. \"\$NVM_DIR/nvm.sh\"

nvm use --lts

cd /var/www/$APP_NAME

npm run build
"

############################
# START PM2
############################

echo -e "${GREEN}Starting PM2...${NC}"

su - $DEPLOY_USER -c "
export NVM_DIR=\"\$HOME/.nvm\"

[ -s \"\$NVM_DIR/nvm.sh\" ] && \. \"\$NVM_DIR/nvm.sh\"

nvm use --lts

cd /var/www/$APP_NAME

pm2 restart $APP_NAME || pm2 start npm \
--name \"$APP_NAME\" \
-- start -- -p $APP_PORT

pm2 save
"

############################
# PM2 STARTUP
############################

echo -e "${GREEN}Configuring PM2 startup...${NC}"

env PATH=$PATH:/home/$DEPLOY_USER/.nvm/versions/node/$(ls /home/$DEPLOY_USER/.nvm/versions/node)/bin \
/home/$DEPLOY_USER/.nvm/versions/node/$(ls /home/$DEPLOY_USER/.nvm/versions/node)/bin/pm2 startup systemd -u $DEPLOY_USER --hp /home/$DEPLOY_USER

############################
# NGINX CONFIG
############################

echo -e "${GREEN}Configuring Nginx...${NC}"

cat > /etc/nginx/sites-available/$APP_NAME <<EOF
server {

    listen 80;

    server_name $DOMAIN www.$DOMAIN;

    client_max_body_size 50M;

    location / {

        proxy_pass http://127.0.0.1:$APP_PORT;

        proxy_http_version 1.1;

        proxy_set_header Upgrade \$http_upgrade;

        proxy_set_header Connection "upgrade";

        proxy_set_header Host \$host;

        proxy_set_header X-Real-IP \$remote_addr;

        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;

        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

ln -sf /etc/nginx/sites-available/$APP_NAME /etc/nginx/sites-enabled/

nginx -t

systemctl enable nginx

systemctl restart nginx

############################
# SSL CERTIFICATE
############################

echo -e "${GREEN}Generating SSL certificate...${NC}"

certbot --nginx \
-d $DOMAIN \
-d www.$DOMAIN \
--non-interactive \
--agree-tos \
-m $EMAIL

############################
# FINAL OUTPUT
############################

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✅ NEXT.JS PRODUCTION READY${NC}"
echo -e "${GREEN}========================================${NC}"

echo ""
echo "Application : $APP_NAME"

echo "Domain      : https://$DOMAIN"

echo "Port        : $APP_PORT"

echo "Branch      : $BRANCH"

echo "Deploy User : $DEPLOY_USER"

echo ""
echo "Project Path:"
echo "/var/www/$APP_NAME"

echo ""
echo "Useful Commands:"
echo ""

echo "PM2 Logs:"
echo "pm2 logs"

echo ""
echo "PM2 List:"
echo "pm2 list"

echo ""
echo "Restart App:"
echo "pm2 restart $APP_NAME"

echo ""
echo "Nginx Status:"
echo "systemctl status nginx"

echo ""
echo -e "${GREEN}🚀 Production environment is ready${NC}"