# Credit Risk Analysis Dashboard

## Overview

This Power BI dashboard presents an interactive analysis of client portfolio dynamics and observed credit default patterns.

The report is based on a mentor-provided training dataset derived from the UCI Bank Marketing dataset. It combines Client-level historical snapshots with SQL-prepared views to monitor changes in the portfolio and explore relationships between client characteristics and observed default status.

The dashboard is designed to demonstrate data modelling, SQL data preparation, DAX measures, and interactive data visualization in Power BI.

## Dashboard Structure

The report consists of four pages.

### 1. Credit Risk Overview

Provides a high-level summary of the client portfolio for the selected snapshot date.

Key indicators:
- Total clients
- Default Cases
- Default Rate
- Average Account Balance
- Net Client Change
- Default Rate compared with a reference target

A date slicer allows users to examine portfolio indicators for individual snapshots.

### 2. Clients Portfolio Dynamics

Shows how the client portfolio changes across weekly snapshots.

Visualizations:
- Total Clients by Snapshot Date
- New Clients by Snapshot Date
- Updated Clients by Snapshot Date

The initial snapshot represents the baseline client portfolio rather than weekly client acquisition. It is therefore excluded from the weekly new client count.

### 3. Balance and Default Analysis

Explores the relationship between account balance and observed default status.

Visualizations:
- Default Rate by Balance Segment
- Client Distribution by Balance Segment
- Default Rate by Debt Category
- Balance Threshold

Clients are segmented into two groups using a balance threshold of −0.50:
- Low Balance: balance below −0.50
- Higher Balance: balance equal to or above −0.50

Debt categories are derived from two indicators: housing loan and personal loan.

### 4. Client Segmentation

Compares observed default rates across client characteristics:
- Job Category
- Education Level
- Marital Status

The visualizations are descriptive and are accompanied by a summary of the statistical analysis.

## Data Model and Preparation

The dashboard uses data prepared in MySQL and imported into Power BI.

Main data sources:
- 'clients_history' — historical client snapshots.
- 'vw_clients_changes' — snapshot-level information about new and updated clients.
- 'Dates' — date dimension used for filtering and time-based analysis.
- 'credit_risk_analysis' — prepared analytical data and reference measures.

Historical snapshots are used to preserve client information across reporting dates. The current client table is maintained separately in the SQL database.

DAX measures are used to calculate portfolio KPIs, default rates, client counts, and changes between snapshots.

## Key Definitions and Methodological Notes

- **Default Rate** is the proportion of clients with an observed default status in a given snapshot. It does not represent the probability of future credit default.
- **Balance Threshold (−0.50)** was identified during the analysis of the training dataset using Optimal Binning. It is an analytical segmentation threshold, not an official lending-policy limit.
- **Low Balance** and **Higher Balance** are analytical client segments based on the account balance.
- **No Debt** refers only to the absence of housing and personal loans in the available data. It does not imply that a client has no other financial obligations.
- New clients are identified by their first appearance in the historical data. Updated clients are identified by comparing client attributes between consecutive snapshots.
- The initial snapshot is treated as the baseline portfolio and is not interpreted as weekly client acquisition.
- Statistical relationships shown in the report are descriptive and do not establish causality.

## Limitations

- The dashboard is based on a limited number of weekly snapshots and does not establish long-term portfolio trends.
- The training dataset is a curated subset of the original UCI Bank Marketing dataset. The selection criteria for the subset are not fully documented.
- The original UCI dataset target relates to term-deposit subscription, whereas this project examines the available observed credit default status.
- The observed default rate should not be interpreted as a forward-looking probability of default.
- The balance threshold was identified using the same training dataset and requires independent validation before any operational use.
- Client segmentation results describe associations and should not be interpreted as standalone credit approval or rejection criteria.

## Data Source

Moro, S., Cortez, P., & Rita, P. (2014). *A Data-Driven Approach to the Success of Bank Telemarketing*. Decision Support Systems, 62, 22–31.

DOI: https://doi.org/10.1016/j.dss.2014.03.001

Original dataset: [UCI Bank Marketing Dataset](https://archive.ics.uci.edu/dataset/222/bank+marketing)

## Tools and Technologies

- MySQL — data storage, preparation, historical snapshots, and SQL views.
- Power BI — data modelling, DAX measures, interactive dashboards, and visualization.