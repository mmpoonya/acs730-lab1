# Lab 7

Instructions for this section will be provided in class and on Blackboard when we reach it.

Put your work for Lab 7 in this folder.

## 1. Pinned Tool Versions
This lab pins `kubectl` **v1.31.1**, `kind` **v0.24.0**, and `kubeconform` **v0.8.0**. Pinning prevents version skew warnings and broken API calls between an unpinned client and a `kind` node image built for a specific Kubernetes minor version, ensuring reproducible results across environments.

## 2. Why `kind` on an EC2 Workstation Instead of EKS
Using `kind` on the existing EC2 workstation is a deliberate cost decision rather than an IAM restriction (`eks:CreateCluster` is permitted in the AWS Academy account). The Learner Lab provides a **$50** budget for the entire term, and an Amazon EKS control plane bills per hour even when idle, whereas `kind` runs cluster components as Docker containers on a workstation already provisioned for the lab.

## 3. Role of Label Selectors
A Deployment's `selector.matchLabels` determines which Pods the Deployment manages and scales, while a Service's `selector` independently matches Pod labels to decide which Pod IPs are added to its Endpoints—neither selector is inherited from the other. If a selector mismatches, a Deployment can create Pods that it does not track or adopt, or a Service's Endpoints can remain empty (`<none>`) so traffic never reaches the Pods.

## 4. Recreating Everything from Nothing (`lab7/scripts/create-cluster.sh`)
A GitHub-hosted runner (`ubuntu-latest`) runs on an ephemeral virtual machine inside GitHub's cloud infrastructure, completely outside the workstation's private network. The `kind` Kubernetes API server binds to `127.0.0.1` inside a Docker container on the EC2 workstation—it has no public IP address, no public DNS record, and is protected behind an AWS Security Group with no inbound route from GitHub's network. Because there is no network path to reach the API server in the first place, no kubeconfig token or secret can solve it; `lab7-ci.yml` works on `ubuntu-latest` only because `kubeconform` validates static YAML files locally without contacting a cluster, whereas `lab7-deploy.yml` requires a self-hosted runner running directly on the workstation beside Docker and `kind`.

### Question 5 — Self-Hosted Runner Security Risk and Residual Risk
A self-hosted runner executes the workflow defined in the triggering commit directly on the EC2 workstation as the local user, inheriting access to the workstation's AWS IAM instance profile, Docker daemon, and local kubeconfig. If a workflow on a public repository were triggered by `pull_request`, any external user could fork the repository, modify `.github/workflows/`, and execute arbitrary code on the workstation. To mitigate this risk, `lab7-deploy.yml` is restricted strictly to `push` events on `main` (never `pull_request`), GitHub repository settings require approval for all external contributors, deployment commands authenticate via the namespace-scoped `deployer` `ServiceAccount` (`lab7/k8s/rbac.yaml`) rather than `cluster-admin`, and the runner service/registration is removed at the end of the lab.

**Residual Risk:** Even with `pull_request` disabled and namespace-scoped Kubernetes RBAC enforced, any push or merged commit to `main` still executes arbitrary shell commands on the host workstation under the runner's OS user account—meaning a compromised maintainer account, malicious dependency pulled during `docker build`, or unreviewed workflow edit merged into `main` still retains full access to the EC2 instance's IAM instance profile (`LabRole`) and host filesystem outside Kubernetes.
