# PyMySQL AWS Lambda Layer

## Purpose

This package contains the PyMySQL Python library required by the AWS Lambda function to establish a connection with the Amazon RDS MySQL database.

## Why Is This Layer Required?

The Lambda function uses PyMySQL to:
- Establish a connection with the Amazon RDS MySQL database.
- Execute SQL queries.
- Insert and update employee records from CSV files.

Instead of bundling the PyMySQL dependency directly with the Lambda application source code (`app.py`), it is maintained separately as an AWS Lambda Layer.

## Package Information

| Property | Details |
|---|---|
| Package Name | pymysql-lambda-layer.zip |
| Library | PyMySQL |
| Version | 1.2.4 |
| Purpose | MySQL database connectivity from AWS Lambda |

## Usage in This Project

This ZIP package is uploaded as an AWS Lambda Layer and attached to the `level5-dr-csv-processor` Lambda function in the Hyderabad region (`ap-south-2`).

It provides the required PyMySQL dependency for the Lambda function to communicate with the Amazon RDS MySQL database.
