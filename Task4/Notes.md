**Task 4 – Least-Privilege IAM Policy**

**Objective**
Create a custom IAM policy for the ci user from Task 3.

The policy grants only the permissions required for:
1.Pushing Docker images to a specific ECR repository.
2.Registering ECS task definitions and deploying to a specific ECS service.
3.Reading build artifacts from a specific S3 bucket.

**Why these permissions are included**

ECR: Allows authentication and Docker image uploads to one repository.
ECS: Allows registering task definitions and updating one existing ECS service.
IAM PassRole: Allows passing only the task role and execution role required by ECS.
S3: Allows listing the specified bucket and downloading its objects.

****iam:PassRole **** is essential for ECS deployments when the task definition specifies task and execution roles. Without it, the pipeline may successfully register the task definition but fail when trying to deploy it.

**What I deliberately left out**

1.ECR repository administration: The pipeline does not need to create or delete repositories.
2.ECR image deletion: The pipeline only needs to publish images.
3.ECS cluster administration: Infrastructure creation is handled separately.
4.ECS service creation/deletion: The pipeline only updates an existing service.
5.IAM administration: The CI user must not create users, roles, or policies.
6.Broad PassRole: Passing arbitrary IAM roles could create a privilege-escalation risk.
7.S3 PutObject: The requirement is read-only access.
8.S3 DeleteObject: The pipeline must not delete build artifacts.
9.Access to other buckets: The policy is restricted to one named bucket.
10.Access to other ECS services: Deployment is restricted to one service.
11.Access to other ECR repositories: Image publishing is restricted to one repository.
