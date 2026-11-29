# Lab 7

Instructions for this section will be provided in class and on Blackboard when we reach it.

Put your work for Lab 7 in this folder.

## 1. Pinned Tool Versions
This lab pins `kubectl` **v1.31.1**, `kind` **v0.24.0**, and `kubeconform` **v0.8.0**. Pinning prevents version skew warnings and broken API calls between an unpinned client and a `kind` node image built for a specific Kubernetes minor version, ensuring reproducible results across environments.

## 2. Why `kind` on an EC2 Workstation Instead of EKS
Using `kind` on the existing EC2 workstation is a deliberate cost decision rather than an IAM restriction (`eks:CreateCluster` is permitted in the AWS Academy account). The Learner Lab provides a **$50** budget for the entire term, and an Amazon EKS control plane bills per hour even when idle, whereas `kind` runs cluster components as Docker containers on a workstation already provisioned for the lab.

## 3. Role of Label Selectors
A Deployment's `selector.matchLabels` determines which Pods the Deployment manages and scales, while a Service's `selector` independently matches Pod labels to decide which Pod IPs are added to its Endpoints—neither selector is inherited from the other. If a selector mismatches, a Deployment can create Pods that it does not track or adopt, or a Service's Endpoints can remain empty (`<none>`) so traffic never reaches the Pods.

