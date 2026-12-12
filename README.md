# AWS Scalable Web Application

**CISN 73A Final Project | Chenmengyi Huang**

This project demonstrates three approaches to deploying a scalable Flask web application on AWS: manual infrastructure provisioning, managed application deployment with Elastic Beanstalk, and Infrastructure as Code (IaC) with CloudFormation.

## Architecture

![AWS architecture diagram](documentation/aws-architecture-diagram.png)

All three deployments were implemented in US West (Oregon), using two Availability Zones (us-west-2a and us-west-2d).

| Component | Part A: Manual | Part B: Elastic Beanstalk | Part C: CloudFormation |
|---|---|---|---|
| Provisioning | AWS Console | Managed platform | YAML template |
| Application | Flask / Gunicorn | Flask / Gunicorn | Flask / Gunicorn |
| Compute | EC2 t3.micro | EC2 t3.micro | EC2 t3.micro |
| Traffic | Application Load Balancer | Application Load Balancer | Application Load Balancer |
| Scaling | Auto Scaling Group | Managed Auto Scaling Group | Managed Auto Scaling Group |
| Monitoring | CloudWatch | Enhanced health | Enhanced health |
| Source | EC2 user data | ZIP source bundle | S3 source bundle |

## Part A — Manual Infrastructure

I configured security groups, an EC2 launch template, an Application Load Balancer, a target group, an Auto Scaling group, and CloudWatch monitoring. EC2 user data installs the application dependencies and configures Gunicorn as a systemd service. The application was successfully accessed through the load balancer, with two healthy targets observed. Auto Scaling also replaced unhealthy instances during troubleshooting.

The self-healing test demonstrated two successful automatic instance replacements, each taking approximately five minutes. The Auto Scaling group restored its desired capacity of two healthy instances across two Availability Zones.

The CloudWatch alarm (`final-web-cpu-alarm`) monitors CPU utilization and detects usage above 70% for two consecutive five-minute evaluation periods. The alarm was verified to be in the OK state during normal operation.

## Part B — Elastic Beanstalk

I deployed the Flask application on Python 3.12 running on Amazon Linux 2023. The environment was configured with a dedicated ALB, two instances, enhanced health reporting, and a rolling deployment policy with a 50% batch size. The scaling configuration used CPU utilization thresholds of 70% and 30%, with minimum and maximum capacity ultimately set to two instances for the deployment exercise.

The initial application version was `v1.0`. An attempted `v2.0` deployment failed because Gunicorn could not import the application module. After correcting the application packaging, the repaired deployment (`v2.1`) progressed through both batches and the environment returned to OK health. The application itself displays version 2.0.
I selected rolling deployment with a 50% batch size to allow one instance to continue serving requests while the other instance was being updated. This approach reduces the risk of downtime without requiring additional temporary EC2 instances.

### Application Version History

| Source Bundle | Deployment Label | Result |
|---|---|---|
| `final-web-app-v1.zip` | v1.0 | Successful initial deployment |
| `final-web-app-v2.zip` | v2.0 | Failed due to a module import error |
| `final-web-app-v2-fixed.zip` | v2.1 | Successful rolling deployment |

The original failed package was retained for educational and troubleshooting purposes. The corrected package is recommended for future deployments.

## Part C — Infrastructure as Code

I uploaded the repaired application ZIP to a private S3 bucket and deployed `cloudformation/template.yaml` through AWS CloudFormation. The template defines an Elastic Beanstalk application, application version, and environment. Elastic Beanstalk provisions the supporting load balancer, Auto Scaling group, EC2 instances, and security groups.

The CloudFormation stack was successfully created, the Elastic Beanstalk environment returned a healthy status, and the web application was successfully accessed. The template contains lab-specific network and IAM settings; these must be adapted before reusing it in another AWS account.

## Repository Structure

```text
aws-scalable-web-app/
├── ec2/
│   └── user-data.sh
├── elastic-beanstalk/
│   ├── application.py
│   ├── requirements.txt
│   ├── Procfile
│   ├── final-web-app-v1.zip
│   ├── final-web-app-v2.zip
│   └── final-web-app-v2-fixed.zip
├── cloudformation/
│   └── template.yaml
├── evidence/
├── documentation/
│   ├── aws-architecture-diagram.png
│   ├── aws-architecture-diagram.svg
│   └── final-project-report.pdf
├── .gitignore
├── AWS Architecture Diagram slack.png
├── cisn73a-stack.yaml
└── README.md
```

## Run Locally

From the repository root, using Python 3.12:

```bash
cd elastic-beanstalk
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m flask --app application run
```

Open `http://127.0.0.1:5000/` to view the application. The `/health` endpoint returns HTTP 200 with `OK`.

## Deploy on AWS

- **Manual:** Configure networking and security groups, create a launch template using `ec2/user-data.sh`, then configure the ALB, target group, Auto Scaling group, and CloudWatch monitoring.
- **Elastic Beanstalk:** Upload the application ZIP, select the Python platform and a load-balanced web server environment, configure IAM access and networking, and deploy. The ZIP must contain `application.py`, `requirements.txt`, and `Procfile` at its root.
- **CloudFormation:** Upload the application ZIP to a private S3 bucket in the deployment region. Update the template's VPC, subnet IDs, IAM roles, and platform version for your account. Create a stack with the correct `ApplicationBucket`, `ApplicationKey`, and `PlatformStack` parameters. Verify stack completion, environment health, and the website URL.

AWS resources may incur charges. Use an authorized account and review permissions, quotas, and costs before deploying. Remove project resources when no longer needed; delete CloudFormation-managed resources through their owning stack and Beanstalk-managed resources through Elastic Beanstalk.

## Troubleshooting and Lessons Learned

| Issue | Investigation and resolution |
|---|---|
| Learner Lab IAM restrictions | Used existing lab roles and permitted operations rather than creating new IAM roles. |
| EC2 user data failed | Corrected the script so the shebang was on the first line and verified application startup and health. |
| Rolling deployment returned HTTP 502 | Inspected Gunicorn, Nginx, and Elastic Beanstalk logs; identified `ModuleNotFoundError` and corrected the application package. |
| Unhealthy EC2 instances | Observed Auto Scaling replace unhealthy instances and verified healthy targets. |

This project helped me understand the relationship between load balancing, instance health, automated recovery, deployment policies, and repeatable infrastructure provisioning.

## Estimated Monthly Cost

| Deployment Approach | Estimated Monthly Cost |
|---|---:|
| Part A — Manual Infrastructure | $48 |
| Part B — Elastic Beanstalk | $48 |
| Part C — CloudFormation | $48 |
| **Total** | **$144** |

These estimates assume continuous operation for 730 hours per month in the US West (Oregon) region, with two t3.micro instances, an Application Load Balancer, EBS storage, public IPv4 addresses, and light application traffic per deployment.

Elastic Beanstalk and CloudFormation simplify infrastructure management without additional service fees for the standard AWS resources used in this project.

These are illustrative estimates, not actual AWS Academy Learner Lab charges. A detailed cost breakdown is included in the final project report.

## Documentation

- [Architecture Diagram](documentation/aws-architecture-diagram.png)
- [Final Project Report](documentation/final-project-report.pdf)
- [Deployment and Cleanup Evidence](evidence/)

The `evidence` directory contains AWS Console screenshots documenting infrastructure deployment, instance health, CloudWatch monitoring, automatic instance replacement, rolling deployments, CloudFormation stack verification, and resource teardown.

The final project report includes a detailed comparison of the three deployment approaches, estimated infrastructure costs, troubleshooting experiences, and lessons learned.

## Resource Cleanup

All project-specific AWS infrastructure was removed after deployment verification and evidence collection to prevent unnecessary charges. Cleanup evidence is available in the `evidence` directory.

The live application endpoints are no longer available following resource teardown.

## Author

Chenmengyi Huang — CISN 73A, AWS Cloud Computing Final Project.
