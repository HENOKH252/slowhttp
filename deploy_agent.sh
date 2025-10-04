#!/bin/bash
# Deploy Agent Script for SlowHTTP C2 System
# Version: 1.0

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
AGENT_FILE="agent.py"
REMOTE_DIR="~/slowhttp_agent"
BACKUP_DIR="~/slowhttp_agent_backup"

# Function to print colored output
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if agent.py exists
if [ ! -f "$AGENT_FILE" ]; then
    print_error "agent.py not found in current directory"
    exit 1
fi

# Check if VPS credentials are provided
if [ $# -lt 3 ]; then
    echo "Usage: $0 <vps_ip> <username> <password>"
    exit 1
fi

VPS_IP=$1
USERNAME=$2
PASSWORD=$3

print_info "Deploying agent to $VPS_IP..."

# Create backup directory on VPS
print_info "Creating backup directory..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$VPS_IP" "mkdir -p $BACKUP_DIR" || {
    print_warning "Could not create backup directory"
}

# Backup existing agent if it exists
print_info "Backing up existing agent..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$VPS_IP" "
    if [ -f $REMOTE_DIR/agent.py ]; then
        cp $REMOTE_DIR/agent.py $BACKUP_DIR/agent.py.$(date +%Y%m%d_%H%M%S)
        echo 'Backup created'
    else
        echo 'No existing agent to backup'
    fi
" || print_warning "Backup failed"

# Create remote directory
print_info "Creating remote directory..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$VPS_IP" "mkdir -p $REMOTE_DIR"

# Upload new agent
print_info "Uploading new agent..."
sshpass -p "$PASSWORD" scp -o StrictHostKeyChecking=no "$AGENT_FILE" "$USERNAME@$VPS_IP:$REMOTE_DIR/"

# Make agent executable
print_info "Making agent executable..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$VPS_IP" "chmod +x $REMOTE_DIR/agent.py"

# Verify installation
print_info "Verifying installation..."
VERSION=$(sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$VPS_IP" "cd $REMOTE_DIR && python3 agent.py --version 2>&1 | grep -oP 'v\K[0-9.]+'" || echo "unknown")

if [ "$VERSION" != "unknown" ]; then
    print_info "Agent v$VERSION deployed successfully to $VPS_IP"
else
    print_error "Agent verification failed"
    exit 1
fi

# Test agent
print_info "Testing agent..."
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$VPS_IP" "cd $REMOTE_DIR && python3 agent.py --help > /dev/null 2>&1" && {
    print_info "Agent test passed"
} || {
    print_error "Agent test failed"
    exit 1
}

print_info "Deployment completed successfully!"