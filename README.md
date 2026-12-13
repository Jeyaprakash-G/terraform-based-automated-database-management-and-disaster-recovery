# Terraform-Based Automated Database Management and Disaster Recovery

## 1. Project Overview

This project implements an automated AWS-based database management and disaster recovery solution using **Terraform (Infrastructure as Code)**.

The primary objective is to automate the movement of data from a local Windows system to AWS cloud infrastructure, process the uploaded data using serverless computing, store the processed records in Amazon RDS MySQL, and maintain a cross-region database replica for disaster recovery.

The solution combines local file monitoring, Python automation, AWS services, Terraform infrastructure provisioning, serverless data processing, centralized database management, and cross-region replication.

It is designed around the requirements of organizations that need a reliable and automated approach to transferring, processing, storing, and protecting business data across AWS regions.

The architecture also provides a foundation for extending the solution to support multiple organizational workloads and regional disaster recovery requirements.

---

## 2. Project Objectives

The main objectives of this project are:

- Automate file uploads from a local Windows system to Amazon S3.
- Implement file monitoring using Python Watchdog.
- Automate cloud uploads using AWS Boto3.
- Provision AWS infrastructure using Terraform.
- Process uploaded CSV files using AWS Lambda.
- Retrieve database credentials securely through AWS Secrets Manager.
- Store processed records in Amazon RDS MySQL.
- Implement automated success and failure notifications using Amazon SNS.
- Monitor application execution through Amazon CloudWatch.
- Maintain a cross-region RDS Read Replica for disaster recovery.
- Improve business continuity and reduce manual intervention in data management operations.

---

## 3. Architecture Overview

The solution consists of two major components:

1. Local-to-Cloud Data Automation.
2. Terraform-Based AWS Infrastructure and Disaster Recovery.

### High-Level Architecture

```text
                  LOCAL WINDOWS SYSTEM
                           |
                           |
                    Input CSV Files
                           |
                           v
                    Python Watchdog
                    (Folder Monitoring)
                           |
                           v
                       AWS Boto3
                           |
                           v
                  AMAZON S3 - PRIMARY
                    (Hyderabad Region)
                           |
                           |
                   S3 Event Notification
                           |
                           v
                    AWS LAMBDA
                 (CSV Processing)
                           |
             +-------------+-------------+
             |             |             |
             v             v             v
       S3 CSV Read    Secrets Manager   CloudWatch
             |             |             |
             |             v             |
             |       DB Credentials      |
             |             |             |
             +-------------+             |
                           |             |
                           v             |
                     Amazon RDS          |
                      MySQL              |
                   (Primary Region)      |
                           |             |
                           v             |
                 Cross-Region Replication|
                           |             |
                           v             |
                  Amazon RDS Read Replica
                   (North Virginia)
                           |
                           |
                    Disaster Recovery


              AWS LAMBDA NOTIFICATIONS
                           |
                           v
                       Amazon SNS
                           |
                           v
                    Email Notification
```

**Note:** The diagram represents the implemented application flow at a high level. Terraform manages the AWS infrastructure, while Python and Boto3 handle local file automation.

---

## 4. AWS Regions

The project uses a multi-region architecture.

| Environment | AWS Region | Purpose |
|---|---|---|
| Primary Region | Asia Pacific (Hyderabad) – ap-south-2 | Main application and database infrastructure |
| DR Region | US East (N. Virginia) – us-east-1 | Cross-region RDS Read Replica |

The primary database handles application data operations, while the secondary region maintains a read replica for disaster recovery purposes.

---

## 5. Technologies and AWS Services Used

### Infrastructure as Code

**Terraform**
- Infrastructure provisioning.
- Resource configuration and management.
- Modular infrastructure design.
- Terraform state management.
- Reusable infrastructure definitions.

### Local Automation

**Python**
- Local file monitoring automation.
- CSV file handling.
- AWS service integration.

**Watchdog**
- Monitors the configured local input directory.
- Detects newly created files.
- Triggers the upload process.

**Boto3**
- AWS SDK for Python.
- Connects the local automation script with Amazon S3.
- Uploads files to the configured S3 bucket.

**Windows Task Scheduler**
- Automates the execution of the local monitoring script.

### AWS Services

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Network isolation and infrastructure connectivity |
| Amazon S3 | Stores uploaded CSV files |
| AWS IAM | Manages access permissions |
| AWS Lambda | Processes CSV files without managing servers |
| AWS Secrets Manager | Securely stores database credentials |
| Amazon RDS MySQL | Primary relational database |
| Amazon RDS Read Replica | Cross-region database replication |
| Amazon SNS | Sends success and failure notifications |
| Amazon CloudWatch | Application logging and monitoring |

---

## 6. Local-to-S3 Automation

The first stage of the project automates the transfer of files from a local Windows machine to Amazon S3.

### Workflow

1. A dedicated input directory is created on the local Windows system.
2. Python Watchdog monitors the configured directory.
3. When a new CSV file is detected, the automation script identifies the file.
4. Boto3 establishes communication with AWS using the configured AWS credentials.
5. The CSV file is uploaded to the primary Amazon S3 bucket.
6. The uploaded object is stored under the configured S3 prefix.

### Local Project Structure

```text
Level5-DR-Automation/
│
├── Level5-DR-Input/
│
├── logs/
│
├── .venv/
│
├── s3_monitor.py
│
├── setup-dr-automation.ps1
│
└── start-monitoring.bat
```

### Important Files

**s3_monitor.py**

- Monitors the local directory.
- Detects new CSV files.
- Uses Boto3 to upload files to Amazon S3.
- Maintains the automation workflow.

**setup-dr-automation.ps1**

- Supports local automation setup.

**start-monitoring.bat**

- Provides a convenient way to start the monitoring script.

**Windows Task Scheduler**

The monitoring script can be configured to execute automatically through Windows Task Scheduler.

---

## 7. Amazon S3 – Primary Data Storage

Amazon S3 acts as the initial cloud storage destination for CSV files uploaded from the local system.

### Configuration

- Primary Region: Hyderabad (ap-south-2)
- Bucket: `level5-dr-hyderabad-678494329917`
- Object Prefix: `incoming/`

### Responsibilities

- Store incoming CSV files.
- Maintain uploaded data objects.
- Provide event notifications for new CSV uploads.
- Support integration with AWS Lambda.
- Provide a foundation for storage lifecycle and replication configurations.

### Event Integration

An S3 event notification is configured to trigger the Lambda processing workflow for matching CSV objects under the configured prefix.

---

## 8. AWS Lambda – Serverless CSV Processing

AWS Lambda performs the application processing without requiring a continuously running EC2 instance.

### Lambda Configuration

| Property | Configuration |
|---|---|
| Function Name | level5-dr-csv-processor |
| Runtime | Python 3.12 |
| Handler | app.lambda_handler |
| Timeout | 60 seconds |
| Memory | 256 MB |
| Dependency | PyMySQL Lambda Layer |

### Processing Workflow

1. Lambda receives an S3 event notification.
2. It identifies the uploaded bucket and object key.
3. It downloads the CSV file from S3.
4. It validates the required CSV columns.
5. It processes employee records.
6. It retrieves database credentials from AWS Secrets Manager.
7. It establishes a connection with Amazon RDS MySQL.
8. It creates the employees table if it does not already exist.
9. It inserts or updates employee records.
10. It commits the database transaction.
11. It publishes the appropriate SNS notification.
12. It writes execution details to CloudWatch Logs.

### CSV Structure

The input CSV file follows this structure:

```csv
employee_id,employee_name,email,department,salary
116,Gokul,gokul@example.com,IT,65000
117,Pradeep,pradeep@example.com,HR,43000
118,Santhosh,santhosh@example.com,Finance,57000
```

The application validates the required columns before processing records.

### Idempotent Processing

The application uses MySQL `INSERT ... ON DUPLICATE KEY UPDATE` logic.

This allows an existing employee record to be updated when the same employee ID is processed again, instead of creating duplicate primary-key records.

---

## 9. PyMySQL – AWS Lambda Layer

PyMySQL is used as a separate Lambda Layer to provide MySQL connectivity to the Lambda application.

### Why a Lambda Layer?

Instead of bundling all external dependencies inside the application source code, the required Python database library is maintained separately.

### Dependency

```text
PyMySQL==1.2.4
```

### Application Usage

```python
import pymysql
```

The PyMySQL Layer is attached to the Lambda function to make the database connectivity library available during execution.

---

## 10. AWS Secrets Manager – Credential Management

AWS Secrets Manager securely stores the credentials required to connect to the primary RDS MySQL database.

### Workflow

1. Database credentials are stored in Secrets Manager.
2. Lambda retrieves the secret using its execution role permissions.
3. The username and password are extracted from the secret.
4. Lambda uses the credentials to establish the MySQL connection.

Database passwords are not hardcoded into the Lambda application source code.

This improves credential management and reduces the risk of exposing sensitive information.

---

## 11. Amazon RDS MySQL – Primary Database

Amazon RDS MySQL is used as the centralized relational database.

### Configuration

| Property | Configuration |
|---|---|
| Database Engine | MySQL |
| Primary Region | Hyderabad (ap-south-2) |
| Database Identifier | level5-dr-hyderabad-mysql |
| Database Name | companydb |
| Port | 3306 |
| Public Accessibility | No |

### Database Operations

The Lambda function performs the following operations:

- Establishes a MySQL database connection.
- Creates the employees table if required.
- Inserts employee records.
- Updates existing records when duplicate employee IDs are encountered.
- Commits successful transactions.
- Rolls back failed transactions.

### Employees Table

```sql
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    department VARCHAR(100) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL
);
```

---

## 12. Cross-Region Database Replication

To support disaster recovery, the project maintains an Amazon RDS Read Replica in a separate AWS region.

### Configuration

| Property | Configuration |
|---|---|
| Primary Database | level5-dr-hyderabad-mysql |
| Primary Region | ap-south-2 |
| Read Replica | level5-dr-north-virginia-replica |
| DR Region | us-east-1 |
| Replication Type | Cross-Region RDS Read Replica |

### Replication Workflow

1. Application records are inserted into the primary RDS MySQL database.
2. Amazon RDS maintains asynchronous replication to the Read Replica.
3. The secondary database receives replicated changes.
4. The Read Replica can be used for read operations.
5. It provides a secondary database environment for disaster recovery planning.

### Disaster Recovery Benefits

- Maintains a secondary database in a geographically separate region.
- Reduces dependency on a single AWS region.
- Provides a foundation for database recovery during regional failures.
- Supports business continuity planning.

**Important:** An RDS Read Replica is not an automatically active-active database. It is generally read-only until promoted. A disaster recovery process must include replica promotion and application connection redirection where required.

---

## 13. Amazon SNS – Email Notifications

Amazon SNS is integrated with the Lambda processing workflow to provide execution notifications.

### SNS Topics

- `level5-dr-success-notification`
- `level5-dr-failure-notification`

### Notification Workflow

**Success Scenario**

- CSV processing completes successfully.
- Database records are committed.
- Lambda publishes a success notification.
- The subscribed email address receives the notification.

**Failure Scenario**

- An error occurs during processing.
- Lambda handles and logs the failure.
- The failure notification workflow can publish an appropriate alert.

SNS improves operational visibility by notifying administrators about application processing results.

---

## 14. Amazon CloudWatch – Monitoring and Logging

Amazon CloudWatch provides monitoring and logging for the application infrastructure.

### Lambda Logs

CloudWatch Logs captures:

- Lambda execution start and completion.
- S3 object processing details.
- CSV validation results.
- Secrets Manager access.
- RDS connection status.
- Database processing results.
- SNS notification publishing.
- Execution errors.

### RDS Monitoring

CloudWatch RDS metrics help monitor:

- CPU utilization.
- Database connections.
- Free storage space.
- Read and write IOPS.
- Read and write throughput.
- Replica lag.

### ReplicaLag

The `ReplicaLag` metric indicates the replication delay between the primary database and its Read Replica.

It is useful for monitoring replication health, but it does not independently prove that a particular CSV batch has been replicated.

---

## 15. Terraform – Infrastructure as Code

Terraform is used to provision and manage the AWS infrastructure required for this solution.

Instead of manually creating every AWS resource through the console, Terraform defines infrastructure in reusable configuration files.

### Terraform Responsibilities

- Configure AWS provider and regions.
- Manage Terraform backend and state.
- Create and configure VPC resources.
- Configure Amazon S3.
- Create IAM roles and policies.
- Deploy AWS Lambda.
- Configure Lambda dependencies and environment variables.
- Provision Amazon RDS MySQL.
- Configure cross-region database replication.
- Configure Amazon SNS resources.
- Manage infrastructure outputs and variables.

### Terraform Project Structure

```text
Level5-Terraform-DR/
│
├── backend.tf
├── provider.tf
├── versions.tf
├── main.tf
├── variables.tf
├── locals.tf
├── outputs.tf
├── terraform.tfvars
├── .terraform.lock.hcl
│
└── modules/
    │
    ├── vpc/
    │
    ├── s3/
    │
    ├── iam/
    │
    ├── lambda/
    │
    ├── rds/
    │
    └── sns/
```

The actual repository structure may include additional supporting configuration files.

### Terraform Backend

The Terraform state is maintained in an Amazon S3 backend.

Backend configuration:

- State bucket: `level5-dr-terraform-state-678494329917`
- Region: `ap-south-2`
- State key: `level5-dr/terraform.tfstate`
- State locking: S3 lockfile
- Encryption: SSE-S3

The backend state bucket is separate from the application data bucket.

### Terraform Modules

The infrastructure is organized into reusable modules.

**VPC Module**
- Manages VPC and associated networking resources.

**S3 Module**
- Manages the application storage bucket and related configurations.

**IAM Module**
- Manages execution roles and required permissions.

**Lambda Module**
- Manages the Lambda function and supporting configurations.

**RDS Module**
- Manages the primary database and Read Replica configurations.

**SNS Module**
- Manages success and failure notification topics.

---

## 16. Terraform Execution Workflow

The general Terraform execution workflow is:

### Step 1 – Initialize

```bash
terraform init
```

Initializes the working directory and downloads the required providers and modules.

### Step 2 – Format

```bash
terraform fmt -recursive
```

Formats Terraform configuration files.

### Step 3 – Validate

```bash
terraform validate
```

Checks the Terraform configuration for syntax and configuration errors.

### Step 4 – Generate Execution Plan

```bash
terraform plan -out=tfplan
```

Generates an execution plan showing the proposed infrastructure changes.

### Step 5 – Apply Infrastructure

```bash
terraform apply tfplan
```

Applies the planned infrastructure changes.

### Step 6 – View Outputs

```bash
terraform output
```

Displays configured Terraform outputs.

**Important:** Terraform commands should be executed from the project root directory. Review the execution plan carefully before applying changes to existing infrastructure.

---

## 17. End-to-End Application Execution

The overall application execution sequence is:

| Step | Component | Operation |
|---|---|---|
| 1 | Local Windows System | CSV file is placed in the input folder |
| 2 | Python Watchdog | Detects the new file |
| 3 | Boto3 | Uploads the file to Amazon S3 |
| 4 | Amazon S3 | Stores the uploaded CSV |
| 5 | S3 Event Notification | Triggers the Lambda processing workflow |
| 6 | AWS Lambda | Downloads and validates the CSV |
| 7 | AWS Secrets Manager | Provides database credentials |
| 8 | Amazon RDS MySQL | Stores the processed records |
| 9 | Amazon SNS | Sends success or failure notification |
| 10 | Amazon CloudWatch | Captures execution logs |
| 11 | RDS Read Replica | Receives cross-region database replication |

---

## 18. Validation and Testing

The project can be validated through the following checks.

### Local Automation Validation

- Start the local monitoring script.
- Place a CSV file in the configured input directory.
- Verify that the file is uploaded to the S3 bucket.
- Confirm the object appears under the configured prefix.

### S3 Validation

- Verify the uploaded CSV object.
- Confirm the bucket and object key.
- Verify the configured event notification.

### Lambda Validation

- Check Lambda execution status.
- Review CloudWatch Logs.
- Confirm CSV processing results.
- Verify database insertion messages.

### RDS Validation

- Connect to the primary RDS database using an authorized MySQL client.
- Execute SQL queries to verify employee records.

Example:

```sql
USE companydb;

SELECT *
FROM employees
ORDER BY employee_id;
```

### SNS Validation

- Verify that the success notification is received.
- Check the SNS publish result in Lambda execution logs.

### Disaster Recovery Validation

- Verify that the Read Replica is available in the DR region.
- Monitor the RDS ReplicaLag metric.
- Compare primary and replica database records using SQL queries.

---

## 19. Security Considerations

Security is an important part of the architecture.

The project follows these practices:

- Database credentials are stored in AWS Secrets Manager.
- IAM roles provide service-level permissions.
- RDS is configured without public accessibility.
- Application access is controlled through AWS networking and security configurations.
- Terraform state is maintained in a dedicated backend bucket.
- Sensitive credentials and passwords must not be committed to GitHub.

Before publishing the repository, ensure that:

- Actual AWS access keys are excluded.
- Database passwords are excluded.
- Sensitive Terraform variable files are excluded.
- Terraform state files are excluded.
- Private keys are excluded.
- Generated cache directories are excluded.

---

## 20. Disaster Recovery Strategy

The project uses a cross-region RDS Read Replica as its database disaster recovery component.

### Primary Region Failure Scenario

If the primary AWS region becomes unavailable, the DR architecture provides a secondary database environment in North Virginia.

The recovery process would involve:

1. Identifying the primary region failure.
2. Evaluating the Read Replica health and replication lag.
3. Promoting the Read Replica when appropriate.
4. Updating application database connectivity to use the promoted database.
5. Validating application and database operations.
6. Restoring normal operations according to the recovery plan.

The Read Replica provides the database recovery foundation. Full application failover and automated regional recovery require additional implementation and testing.

---

## 21. Project Benefits

- Automated local-to-cloud data transfer.
- Reduced manual file upload operations.
- Centralized relational database management.
- Infrastructure provisioning through Terraform.
- Serverless CSV processing.
- Secure database credential management.
- Automated email notifications.
- Centralized application monitoring.
- Cross-region database replication.
- Improved disaster recovery readiness.
- Reusable and modular infrastructure design.

---

## 22. Future Enhancements

Potential future improvements include:

- Support for additional database engines.
- Multi-organization workload separation.
- Automated disaster recovery orchestration.
- Application endpoint redirection during failover.
- Recovery Time Objective (RTO) and Recovery Point Objective (RPO) measurement.
- Automated replication validation.
- Enhanced CloudWatch dashboards and alarms.
- CI/CD integration for Terraform and application deployments.
- Expanded security and compliance controls.

These are potential enhancements and should not be considered implemented unless separately developed and tested.

---

## 23. Repository Structure

The GitHub repository is organized to separate infrastructure code, application code, automation scripts, architecture documentation, and supporting evidence.

```text
terraform-based-automated-database-management-and-disaster-recovery/
│
├── README.md
│
├── terraform/
│   ├── Root Terraform Configuration
│   └── modules/
│
├── lambda/
│   ├── app.py
│   └── layers/
│       └── pymysql/
│
├── local-to-s3-automation/
│   ├── s3_monitor.py
│   ├── requirements.txt
│   ├── setup-dr-automation.ps1
│   └── start-monitoring.bat
│
├── architecture/
│   └── architecture-diagram.png
│
├── screenshots/
│   ├── s3-upload.png
│   ├── lambda-execution.png
│   ├── cloudwatch-logs.png
│   ├── sns-notification.png
│   └── rds-replica.png
│
└── docs/
    └── project-notes.md
```

---

## 24. Conclusion

This project demonstrates how Terraform, Python automation, and AWS managed services can be combined to build an automated database management and disaster recovery solution.

Starting from a local Windows system, the solution automates file monitoring and uploads, processes data using AWS Lambda, stores records in Amazon RDS MySQL, and maintains a cross-region Read Replica for disaster recovery.

By combining Infrastructure as Code, serverless computing, secure credential management, monitoring, and database replication, the architecture provides a foundation for reliable and scalable cloud-based data management.

The project also demonstrates practical implementation and integration of multiple AWS services in an end-to-end workflow.

---

**Technologies:** Terraform | AWS | Python | Boto3 | Watchdog | Amazon S3 | AWS Lambda | PyMySQL | Amazon RDS MySQL | AWS Secrets Manager | Amazon SNS | Amazon CloudWatch
