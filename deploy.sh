#!/bin/bash

# Centralized Logging Architecture Deployment Script
# This script automates the deployment of the Terraform configuration

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        print_error "Terraform is not installed. Please install Terraform >= 1.0"
        exit 1
    fi
    
    # Check Terraform version
    TF_VERSION=$(terraform version -json | jq -r '.terraform_version')
    print_status "Terraform version: $TF_VERSION"
    
    # Check if AWS CLI is configured
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "AWS CLI is not configured. Please run 'aws configure'"
        exit 1
    fi
    
    # Check if terraform.tfvars exists
    if [ ! -f "terraform.tfvars" ]; then
        print_warning "terraform.tfvars not found. Creating from example..."
        if [ -f "terraform.tfvars.example" ]; then
            cp terraform.tfvars.example terraform.tfvars
            print_warning "Please edit terraform.tfvars with your specific values before continuing"
            exit 1
        else
            print_error "terraform.tfvars.example not found"
            exit 1
        fi
    fi
    
    print_success "Prerequisites check completed"
}

# Function to validate configuration
validate_config() {
    print_status "Validating Terraform configuration..."
    
    if ! terraform validate; then
        print_error "Terraform configuration validation failed"
        exit 1
    fi
    
    print_success "Configuration validation completed"
}

# Function to initialize Terraform
init_terraform() {
    print_status "Initializing Terraform..."
    
    if ! terraform init; then
        print_error "Terraform initialization failed"
        exit 1
    fi
    
    print_success "Terraform initialization completed"
}

# Function to plan deployment
plan_deployment() {
    print_status "Planning Terraform deployment..."
    
    if ! terraform plan -out=tfplan; then
        print_error "Terraform plan failed"
        exit 1
    fi
    
    print_success "Terraform plan completed"
}

# Function to apply deployment
apply_deployment() {
    print_status "Applying Terraform deployment..."
    
    if ! terraform apply tfplan; then
        print_error "Terraform apply failed"
        exit 1
    fi
    
    print_success "Terraform deployment completed"
}

# Function to show outputs
show_outputs() {
    print_status "Deployment outputs:"
    terraform output
}

# Function to cleanup
cleanup() {
    print_status "Cleaning up temporary files..."
    rm -f tfplan
    print_success "Cleanup completed"
}

# Main deployment function
deploy() {
    print_status "Starting centralized logging architecture deployment..."
    
    check_prerequisites
    validate_config
    init_terraform
    plan_deployment
    
    echo
    print_warning "Review the plan above. Do you want to proceed with the deployment? (y/N)"
    read -r response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        apply_deployment
        show_outputs
        cleanup
        print_success "Deployment completed successfully!"
    else
        print_warning "Deployment cancelled by user"
        cleanup
        exit 0
    fi
}

# Function to destroy resources
destroy() {
    print_status "Destroying centralized logging architecture..."
    
    check_prerequisites
    init_terraform
    
    echo
    print_warning "This will destroy all resources. Are you sure? (y/N)"
    read -r response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        if terraform destroy; then
            print_success "Resources destroyed successfully!"
        else
            print_error "Failed to destroy resources"
            exit 1
        fi
    else
        print_warning "Destruction cancelled by user"
        exit 0
    fi
}

# Function to show help
show_help() {
    echo "Centralized Logging Architecture Deployment Script"
    echo
    echo "Usage: $0 [COMMAND]"
    echo
    echo "Commands:"
    echo "  deploy   Deploy the centralized logging architecture (default)"
    echo "  destroy  Destroy all resources"
    echo "  help     Show this help message"
    echo
    echo "Examples:"
    echo "  $0 deploy"
    echo "  $0 destroy"
}

# Main script logic
case "${1:-deploy}" in
    deploy)
        deploy
        ;;
    destroy)
        destroy
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac 