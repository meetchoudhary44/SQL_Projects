
Zentro – Recruitment Funnel Analysis

End-to-End SQL Data Analytics Project | PostgreSQL

📌 Project Overview

This project focuses on analyzing Zentro’s recruitment funnel to identify hiring bottlenecks, understand candidate drop-offs, and uncover factors affecting recruitment efficiency.

Using PostgreSQL, I analyzed recruitment data across multiple stages of the hiring journey, moving from overall funnel performance to recruiter-, department-, location-, and role-level analysis.

The objective was to translate recruitment data into actionable business insights that could help improve hiring outcomes and reduce delays in closing requisitions.

🎯 Business Problem

Zentro was facing challenges with recruitment requisitions remaining open beyond its internal 45-day hiring target.

This resulted in:

* Delays in fulfilling hiring requirements.
* Potential impact on client satisfaction.
* Increased dependency on paid recruitment platforms to source additional candidates.

The key business question was:

Where is the recruitment process losing candidates, and what factors are contributing to prolonged requisition closure times?

🔍 Analysis Approach

The analysis followed a structured, step-by-step approach:

1. Recruitment Funnel Analysis

* Examined candidate progression across recruitment stages.
* Calculated stage-wise conversion and drop-off rates.
* Identified the stage contributing to the highest candidate leakage.

2. Single-Attribute Analysis

Analyzed Offer-to-Joining drop-offs independently across:

* Recruiters
* Departments
* Locations
* Job roles

Shortlisted high-volume categories for further investigation.

3. Combined Attribute Analysis

Combined recruiter, department, location, and role dimensions to identify high-impact recruitment segments.

Applied volume and drop-off thresholds to prioritize meaningful intersections rather than relying on drop-off percentages alone.

4. Deep-Dive Investigation

Conducted detailed comparisons across selected recruitment segments, particularly:

* Guwahati – Operations – Field Executive: Compared recruiter-level Offer-to-Joining outcomes.
* Surat – Mobility – Cab Driver: Investigated differences in recruitment volume and potential workload concentration.

📊 Key Findings

* Offer-to-Joining emerged as the biggest leakage point, with a drop-off rate of 24.46%.
* The overall average stage drop-off rate was 11.24%.
* Recruiter-level comparisons revealed substantial differences within the same recruitment segment.
* In Guwahati’s Field Executive segment, Abhishek Rawat recorded a 61.15% drop-off rate compared with Yash Singh’s 34.95%.
* In Surat’s Cab Driver segment, Ishita Iyer’s recruitment workload was substantially higher than that of other recruiters, indicating a potential capacity constraint requiring further investigation.

💡 Business Recommendations

1. Investigate candidate engagement and offer management practices at the Offer-to-Joining stage.
2. Review recruiter-level performance differences within comparable hiring segments.
3. Assess workload distribution and recruitment capacity in high-volume locations.
4. Monitor Offer-to-Joining conversion and drop-off rates regularly.
5. Prioritize interventions using both recruitment volume and drop-off rates.

🛠️ Tools & Technologies

* Database: PostgreSQL
* Querying Language: SQL
* Analysis Techniques: CTEs, Joins, Aggregate Functions, Window Functions, Percentile Calculations, Conditional Aggregation and Multi-Dimensional Analysis.

📁 Project Structure

* SQL/ – SQL scripts used for exploration, funnel analysis and deep dives.
* Report/ – Final recruitment funnel analysis report.

📄 Final Report

The accompanying PDF presents the complete business investigation, analytical findings, and recommendations in a leadership-friendly format.

⚠️ Dataset Note

The raw dataset is not included in this repository because of its large file size. The SQL scripts and final analytical report are provided for project review.

⸻

Project Focus: Transforming recruitment data into actionable insights through structured SQL analysis and business-oriented problem solving.
