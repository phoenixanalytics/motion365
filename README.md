**Project overview**

This project uses synthetically generated data for a fictional fitness app called Motion365. Data requirements and business rules were defined to simulate a realistic commercial environment, with ChatGPT used to generate the underlying dataset. The data comprise 30,000 users, over 22 million app events, and associated payment, subscription and product data. No real customer data have been used.

**Data architecture**

The generated data were ingested into Snowflake and transformed using dbt. The data architecture comprises a staging layer, dimension and fact tables, and nine analytical marts. Data quality tests and model documentation were implemented throughout the transformation process.

The analytical marts form the basis of the Python analysis presented in this repository. The full model lineage is below.

**Reporting period and limitations**

The reporting period covers January 2025 to December 2026, although some users were registered before this period to simulate an established customer base.

Performance analysis primarily focuses on Q4 2026, with quarter-on-quarter and year-on-year comparisons supported by longer-term trends.

Due to the dataset's observation cutoff, registration retention metrics include only users with a fully observable retention window. Consequently, Q4 2026 retention metrics, particularly D30, do not represent the entire registration cohort.

<img width="1465" height="680" alt="Final lineage" src="https://github.com/user-attachments/assets/1157300a-45de-49f5-809c-3929b7634e31" />
