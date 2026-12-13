# Level 5 – Disaster Recovery Application

## Project Overview

This repository contains the AWS Lambda application code used in the Level 5 Disaster Recovery (DR) project.

The application processes CSV files uploaded to an Amazon S3 bucket and inserts the records into an Amazon RDS MySQL database.

## Application Workflow

The application follows this workflow:

1. A CSV file is uploaded to the Hyderabad DR S3 bucket.
2. An S3 ObjectCreated event triggers the AWS Lambda function.
3. Lambda executes the `app.py` application.
4. The application retrieves database credentials from AWS Secrets Manager.
5. It reads and validates the CSV file stored in S3.
6. Valid records are inserted or updated in Amazon RDS MySQL.
7. Processing results can be monitored through Amazon CloudWatch logs.

## AWS Services Used

- Amazon S3
- AWS Lambda
- AWS Secrets Manager
- Amazon RDS (MySQL)
- Amazon CloudWatch
- AWS SNS

## Repository Structure

```text
Level5-DR-Application/
│
├── README.md
└── app.py
```

## Application Configuration

The Lambda function uses the following environment variables:

| Variable | Description |
|---|---|
| DB_HOST | RDS database endpoint |
| DB_NAME | Database name |
| SECRET_ARN | Secrets Manager secret ARN |

Database credentials are securely retrieved from AWS Secrets Manager.

## CSV File Format

The application expects CSV files with the following columns:

```csv
employee_id,employee_name,email,department,salary
101,Arun Kumar,arun@example.com,IT,45000
102,Priya,priya@example.com,HR,38000
103,Karthik,karthik@example.com,Finance,42000
```

## Runtime Requirements

- Python 3.12
- PyMySQL library
- AWS Lambda execution role with the required permissions

## Deployment

The application is intended to be packaged and deployed as an AWS Lambda function using Terraform.

The Terraform infrastructure code will retrieve this application source code from this private GitHub repository as part of the deployment workflow.

## Security

- This is a private repository.
- Database credentials must not be hardcoded in the application.
- Credentials are retrieved from AWS Secrets Manager.
- AWS access keys, passwords, and other sensitive information must not be committed to this repository.

## Project Purpose

This application is part of the Level 5 AWS Disaster Recovery implementation, designed to process CSV data in the DR environment using AWS managed services.
