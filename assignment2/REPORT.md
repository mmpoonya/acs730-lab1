# Assignment 2 — Configuration Management Automation with Ansible and Packer

## 1. Introduction

The objective of this assignment is to implement and evaluate two approaches to automated configuration management using Terraform, Ansible, GitHub Actions, and Packer on Amazon Web Services (AWS).

The first approach provisions an EC2 instance using Terraform and configures the Nginx web server after launch using an Ansible role. The second approach uses Packer to create a golden Amazon Machine Image (AMI) containing the same web server configuration before deployment.

Both approaches use the same Ansible role to maintain consistency and eliminate duplicated configuration logic. The assignment evaluates configuration idempotency, deployment automation, security, deployment performance, and operational trade-offs.

## 2. Secure Connection Method

AWS Systems Manager (SSM) was selected as the connection method for integrating Ansible into the GitHub Actions deployment pipeline.

SSM eliminates the requirement for inbound SSH connections and long-lived SSH private keys. The GitHub Actions runner uses temporary AWS session credentials to communicate with EC2 through Systems Manager. An S3 bucket is used for transferring temporary Ansible files.

This approach reduces the attack surface, simplifies credential management, and allows the configuration process to run automatically without manual intervention.

## 3. Boot-to-Ready Measurement

Both deployment approaches were evaluated using the same instance type, operating system, AWS region, network environment, and web server configuration.

The measurement started at the EC2 instance's recorded launch time and ended when the web server first returned HTTP status 200 with the expected webpage content.

| Deployment approach | Boot-to-ready time |
| -- | -- |
| Terraform + Ansible | 110 seconds |
| Packer golden AMI | 20 seconds |
| Time saved | 90.0 seconds |
| Percentage reduction | 81.8% |

The Packer image build took approximately 6 minutes 17 seconds. This preparation time was excluded from the boot-to-ready measurement because it occurred before the EC2 instance was launched.

## 4. Comparison and Recommendations

### Deployment performance

The Terraform and Ansible approach performs configuration after the EC2 instance is launched. The instance must establish connectivity with Systems Manager before Ansible can install software packages, deploy configuration files, and start the web server.

The golden AMI approach moves these configuration operations into the image-building process. Consequently, newly launched instances do not need to download and install Nginx or execute the configuration role before serving requests.

### Teams deploying dozens of times per day

For teams that frequently launch or replace instances, I recommend using pre-built and validated golden AMIs, particularly when multiple instances share the same configuration.

The image-building process introduces an upfront cost, but the resulting image can be reused across many deployments. This provides more predictable instance startup times and reduces dependency on external package repositories during deployment.

Golden AMIs are particularly suitable for Auto Scaling Groups because new instances can become available without waiting for a separate configuration management operation. However, the team must maintain an automated image-building and testing process and rebuild images whenever operating system or application dependencies change.

### Teams deploying once per month

For teams managing a small number of long-lived servers and deploying infrequently, I recommend Terraform combined with Ansible.

Ansible allows existing servers to be updated without rebuilding and replacing their machine images. Its idempotent configuration management capabilities simplify maintenance, security patching, and configuration updates.

Although configuring instances after launch may increase deployment time, this additional cost may be acceptable when deployments occur infrequently.

### Security patching and configuration consistency

Ansible can apply security patches directly to running instances. However, differences in package availability and changes to upstream repositories may lead to inconsistent results unless package versions and dependencies are controlled.

Golden AMIs provide greater consistency because instances launched from the same image begin with the same installed software and configuration. However, an outdated image may contain vulnerable packages. Security updates require rebuilding the image, validating it, and replacing existing instances or patching them separately.

Both approaches therefore require appropriate version management, security testing, and maintenance processes.

## 5. Conclusion

This assignment demonstrates that Terraform, Ansible, and Packer serve complementary purposes in automated cloud infrastructure management.

Terraform provides infrastructure provisioning, Ansible defines and maintains the desired server configuration, and Packer enables that configuration to be packaged into a reusable machine image.

For a cloud-native environment that frequently scales and replaces instances, I would adopt a golden AMI approach using Ansible as the shared configuration definition. For smaller environments containing long-lived servers, I would use Ansible directly for ongoing configuration management.

The appropriate approach depends on deployment frequency, instance lifecycle, security requirements, operational complexity, and the measured cost of preparing and launching infrastructure.

