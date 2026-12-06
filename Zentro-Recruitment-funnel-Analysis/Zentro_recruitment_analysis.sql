-- ============================================================
-- 1. DATASET SETUP & TABLE CREATION
-- Purpose: Create and load the core recruitment project tables
-- ============================================================

-- 1.1 Create and load requisition table

CREATE TABLE calendar (
    date DATE,
    day INTEGER,
    day_name VARCHAR(20),
    week INTEGER,
    month_number INTEGER,
    month_name VARCHAR(20),
    quarter VARCHAR(10),
    year INTEGER,
    financial_year VARCHAR(10),
    weekday_weekend VARCHAR(20),
    is_month_end BOOLEAN,
    is_quarter_end BOOLEAN,
    is_year_end BOOLEAN
);

-- Data imported using pgAdmin Import/Export Data



-- 1.2 Create and load interview table

CREATE TABLE interview (
    candidate_id VARCHAR(50),
    job_id VARCHAR(50),
    applicant_name VARCHAR(150),
    gender VARCHAR(20),
    age INTEGER,
    phone_number VARCHAR(30),
    state VARCHAR(100),
    city VARCHAR(100),
    application_source VARCHAR(100),
    application_date DATE,
    resume_score NUMERIC,
    experience_years NUMERIC,
    education VARCHAR(100),
    vehicle_owned VARCHAR(20),
    license_status VARCHAR(20),
    interview_mode VARCHAR(50),
	telecaller VARCHAR(50),
    interview_date DATE,
    interview_status VARCHAR(50),
    interview_round VARCHAR(50),
    final_status VARCHAR(50),
    rejection_reason VARCHAR(150),
    offer_date DATE,
    joining_date DATE,
    days_to_join INTEGER,
    expected_salary NUMERIC,
    offered_salary NUMERIC,
    background_verification VARCHAR(50),
    document_verification VARCHAR(50),
    training_completed VARCHAR(50),
    joining_status VARCHAR(50),
    recruiter VARCHAR(100)
);

-- Data imported using pgAdmin Import/Export Data



-- 1.3 Create and load requisition table

CREATE TABLE requisition (
    job_id VARCHAR(50),
    company_name VARCHAR(150),
    position VARCHAR(150),
    department VARCHAR(100),
    employment_type VARCHAR(50),
    priority VARCHAR(50),
    hiring_manager VARCHAR(150),
    recruitment_start_date DATE,
    expected_closing_date DATE,
    location VARCHAR(150),
    state VARCHAR(100),
    zone VARCHAR(50),
    open_positions INTEGER,
    salary_min NUMERIC,
    salary_max NUMERIC,
    experience_required VARCHAR(100),
    education VARCHAR(100),
    shift VARCHAR(50),
    work_mode VARCHAR(50),
    recruiter VARCHAR(100),
    status VARCHAR(50),
    remarks TEXT,
    actual_hires INTEGER,
    closing_date DATE
);

-- Data imported using pgAdmin Import/Export Data



-- ============================================================
-- 2. SANITY CHECKS & DATA VALIDATION
-- Purpose: Verify row counts, uniqueness, missing values, and
--          basic data integrity before starting the analysis
-- ============================================================


-- 2.1 Check row counts for all three tables

SELECT COUNT(*) AS requisition_rows
FROM requisition;

SELECT COUNT(*) AS interview_rows
FROM interview;

SELECT COUNT(*) AS calendar_rows
FROM calendar;


-- 2.2 Check distinct Job IDs in the requisition table

SELECT COUNT(DISTINCT job_id) AS distinct_job_ids
FROM requisition;


-- 2.3 Check distinct Candidate IDs in the interview table

SELECT COUNT(DISTINCT candidate_id) AS distinct_candidate_ids
FROM interview;


-- 2.4 Check whether all Job IDs in interview exist in requisition

SELECT COUNT(*) AS unmatched_job_ids
FROM interview i
LEFT JOIN requisition r
    ON i.job_id = r.job_id
WHERE r.job_id IS NULL;


-- 2.5 Check date ranges in the requisition table

SELECT
    MIN(recruitment_start_date) AS earliest_recruitment_start,
    MAX(recruitment_start_date) AS latest_recruitment_start,
    MIN(closing_date) AS earliest_closing_date,
    MAX(closing_date) AS latest_closing_date
FROM requisition;


-- 2.6 Check date ranges in the interview table

SELECT
    MIN(application_date) AS earliest_application,
    MAX(application_date) AS latest_application,
    MIN(interview_date) AS earliest_interview,
    MAX(interview_date) AS latest_interview,
    MIN(joining_date) AS earliest_joining,
    MAX(joining_date) AS latest_joining
FROM interview;



-- ===========================================================================
-- 3. BASELINE & FUNNEL DEFINITION
-- Purpose: Establish the recruitment funnel stages and
--          baseline candidate/requisition volumes
-- ===========================================================================

Select count(distinct(job_id)) as Total_Requisition 
from requisition ;

Select count(distinct(Candidate_ID)) as Total_Application 
from interview ;

Select count(distinct(Candidate_ID)) as Total_Interviews 
from interview 
where Interview_Status = 'Completed';

Select count(distinct(Candidate_ID)) as Total_Selection 
from interview 
where Interview_Status = 'Completed' 
	and Final_Status = 'Selected';

Select count(distinct(Candidate_ID)) as Total_offers 
from interview 
where Interview_Status = 'Completed' 
	and Final_Status = 'Selected' 
	and Offer_Date is not null;

Select count(distinct(Candidate_ID)) as Total_joins from interview 
where Interview_Status = 'Completed' 
	and Final_Status = 'Selected' 
	and Offer_Date is not null 
	and Joining_Status = 'Joined';


SELECT PERCENTILE_CONT(0.5)
    	WITHIN GROUP (
        ORDER BY closing_date - recruitment_start_date) AS median_time_to_fill
FROM requisition
WHERE status = 'Filled';


select count(distinct(Job_ID)) as requisitions_crossed_45_days
from (select Job_ID , closing_date - recruitment_start_date as Time_taken
		from requisition
		WHERE status = 'Filled') as TT
where Time_taken > 45 ;


Select round(count(distinct(Candidate_ID))*100.0/(Select count(distinct(Candidate_ID)) from interview),2) as Total_conversion_rate
from interview 
where Interview_Status = 'Completed' 
	and Final_Status = 'Selected' 
	and Offer_Date is not null 
	and Joining_Status = 'Joined';


-- ============================================================
-- BASELINE FINDINGS
-- ============================================================

-- Findings:
-- 1. The recruitment funnel is defined as:
--    Requisition → Application → Interview → Selection → Offer → Joining.
--
-- 2. Baseline volumes were established for each stage of the
--    recruitment funnel, from requisitions through final joins.
--
-- 3. Median Time to Fill is 39 days for filled requisitions,
--    representing the typical time required to fill a position.
--
-- 4. 203 filled requisitions took more than 45 days to close,
--    indicating that a subset of positions exceeded the defined
--    45-day hiring threshold.
--
-- Business Implications:
-- 1. The baseline provides a clear view of the overall recruitment
--    funnel and establishes the reference point for further analysis.
--
-- 2. The 39-day median time to fill provides a benchmark against
--    which hiring efficiency can be evaluated.
--
-- 3. The 203 requisitions crossing 45 days indicate potential
--    opportunities to investigate hiring delays and identify the
--    segments or process stages contributing to longer hiring cycles.




-- ============================================================
-- 4. FUNNEL CONVERSION & DROP-OFF ANALYSIS
-- Purpose: Measure stage-to-stage conversion and identify
--          confirmed candidate drop-offs
-- ============================================================

CREATE view recruitment_funnel_analysis as 
SELECT 1 as Stage_order,'Application → Interview' AS transition,
		round((Select count(distinct(Candidate_ID))
			from interview 
			where Interview_Status = 'Completed')*100.0/ count(distinct(Candidate_ID)),2) as Conversion_Rate,

			(Select count(distinct(Candidate_ID))
			from interview 
			where Interview_Status = 'Completed') as Moved_on_candidates,
			
			(Select count(distinct(Candidate_ID))
			from interview 
			where Interview_Status = 'No Show') as Confirmed_Drop_off_Volume,
			
 		round((Select count(distinct(Candidate_ID))
			from interview 
			where Interview_Status = 'No Show')*100.0/ count(distinct(Candidate_ID)),2)as Confirmed_Drop_off_Rate
from interview

UNION ALL

SELECT 2,'Interview → Selection' AS transition,
	   round((Select count(distinct(Candidate_ID))
				from interview 
				where Interview_Status = 'Completed' 
					and Final_Status = 'Selected')*100.0/count(distinct(Candidate_ID)),2)as Conversion_Rate,

		(Select count(distinct(Candidate_ID))
				from interview 
				where Interview_Status = 'Completed' 
					and Final_Status = 'Selected') as Moved_on_candidates,

		(Select count(distinct(Candidate_ID)) 
				from interview 
				where Interview_Status = 'Completed' 
					and Final_Status = 'Rejected') as Confirmed_Drop_off_Volume,
														
		round((Select count(distinct(Candidate_ID)) 
				from interview 
				where Interview_Status = 'Completed' 
					and Final_Status = 'Rejected')*100.0/count(distinct(Candidate_ID)),2) as Confirmed_Drop_off_Rate
from interview 
where Interview_Status = 'Completed'

UNION ALL

SELECT 3,'Selection → Offer' AS transition,
	   round((Select count(distinct(Candidate_ID))
				from interview 
				where Interview_Status = 'Completed' 
					and Final_Status = 'Selected'
					and Offer_Date is not null)*100.0/count(distinct(Candidate_ID)),2) as Conversion_Rate,

		(Select count(distinct(Candidate_ID))
				from interview 
				where Interview_Status = 'Completed' 
					and Final_Status = 'Selected'
					and Offer_Date is not null) as Moved_on_candidates,

		(count(distinct(Candidate_ID)))-(Select count(distinct(Candidate_ID))
												from interview 
												where Interview_Status = 'Completed' 
													and Final_Status = 'Selected'
													and Offer_Date is not null) as Confirmed_Drop_off_Volume,
		 
		round(((count(distinct(Candidate_ID)))-(Select count(distinct(Candidate_ID))
												from interview 
												where Interview_Status = 'Completed' 
													and Final_Status = 'Selected'
													and Offer_Date is not null))*100.0/ count(distinct(Candidate_ID)),2) as Confirmed_Drop_off_Rate
from interview 
where Interview_Status = 'Completed' 
	and Final_Status = 'Selected'

UNION ALL

SELECT 4,'Offer → Joining' AS transition,
		ROUND((Select count(distinct(Candidate_ID))
		from interview 
		where Interview_Status = 'Completed' 
			and Final_Status = 'Selected' 
			and Offer_Date is not null 
			and Joining_Status = 'Joined')*100.0/ count(distinct(Candidate_ID)),2) as Conversion_Rate, 

		(Select count(distinct(Candidate_ID))
		from interview 
		where Interview_Status = 'Completed' 
			and Final_Status = 'Selected' 
			and Offer_Date is not null 
			and Joining_Status = 'Joined') as Moved_on_candidates,

		(Select count(distinct(Candidate_ID))
		from interview 
		where Interview_Status = 'Completed' 
			and Final_Status = 'Selected' 
			and Offer_Date is not null 
			and Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')) as Confirmed_Drop_off_Volume,

		round((Select count(distinct(Candidate_ID))
		from interview 
		where Interview_Status = 'Completed' 
			and Final_Status = 'Selected' 
			and Offer_Date is not null 
			and Joining_Status in ('Canceled','No Show','Offer Declined','Rejected'))*100.0/count(distinct(Candidate_ID)),2) as Confirmed_Drop_off_Rate
 

from interview 
where Interview_Status = 'Completed' 
	and Final_Status = 'Selected'
	and Offer_Date is not null;



Select * from recruitment_funnel_analysis;

select round(avg(Confirmed_Drop_off_Rate),2) as AVG_drop_rate from recruitment_funnel_analysis;

-- ============================================================
-- STEP 4 FINDINGS — FUNNEL CONVERSION & DROP-OFF ANALYSIS
-- ============================================================
--
-- Findings:
-- 1. Application → Interview conversion rate is 64.03%,
--    with 16,709 confirmed candidate drop-offs.
--
-- 2. Interview → Selection conversion rate is 85.78%,
--    with 15,588 confirmed candidate drop-offs.
--
-- 3. Selection → Offer conversion rate is 100.00%,
--    with no confirmed drop-offs at this stage.
--
-- 4. Offer → Joining conversion rate is 59.03%,
--    with 26,923 confirmed candidate drop-offs.
--
-- 5. The average drop-off rate across the four funnel stages
--    is 11.24%. The 1.5× average threshold is 16.86%.
--
-- 6. Offer → Joining has the highest confirmed drop-off rate
--    at 24.46%, exceeding the 1.5× average threshold.
--  ******  Therefore, Offer → Joining is identified as the primary
--  ******  major drop-off stage for further investigation.
--
-- Business Implications:
-- 1. The recruitment funnel performs strongly from Selection
--    to Offer, with a 100% conversion rate.
--
-- 2. Offer → Joining represents the largest candidate loss
--    and is the primary area requiring further investigation.
--
-- 3. The Application → Interview and Interview → Selection
--    stages also show measurable candidate drop-offs and
--    can be evaluated during subsequent analysis.
--
-- ============================================================




-- ============================================================
-- STEP 5 — OFFER → JOINING SEGMENTATION
-- ============================================================
-- Purpose:
-- Identify segments with higher Offer → Joining drop-off
-- across Source, Recruiter, Department, Location, and Role.
--
-- Benchmark:
-- Overall Offer → Joining drop-off = 24.46%
--
-- ============================================================

Create view offer_joining_analysis as 
	Select i.Candidate_ID, 
		i.Application_Source as source, 
		i.Offer_Date,
		i.Joining_Status,
		i.Recruiter,
		r.Job_ID,
		r.Position as role,
		r.Department, 
		r.Employment_Type,
		r.Location
	from interview as i
	left join requisition as r
	on i.Job_ID = r.Job_ID
	where i.Offer_Date is not null;


-- STEP 5.1 — OFFER → JOINING BY SOURCE
-- Compare Offer → Joining drop-off across candidate sources.

with CTE1 as (Select 
				source,
				count(*) as offered
			from offer_joining_analysis
			group by source),

CTE2 as (select 
			Source,
			count(*) as dropped
		from offer_joining_analysis 
		where Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')
		group by source)
		
select c.source, 
	c.offered as offered,
	t.dropped as confirm_drop_off_volume,
	round((t.dropped*100.0)/c.offered,2) as drop_off_percentage  
from CTE1 as c join CTE2 as t 
on c.source = t.source
order by drop_off_percentage desc;

-- Findings:
-- 1. Source-wise drop-off rates are consistent, ranging from
--    23.45% to 25.61% versus the 24.46% overall baseline.
--
-- Business Implication:
-- Application source does not appear to be a significant
-- driver of Offer → Joining drop-off.



-- STEP 5.2 — OFFER → JOINING BY RECRUITER
-- Compare Offer → Joining drop-off across recruiters.

with CTE1 as (Select 
				Recruiter,
				count(*) as offered
			from offer_joining_analysis
			group by Recruiter),

CTE2 as (select 
			Recruiter,
			count(*) as dropped
		from offer_joining_analysis 
		where Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')
		group by Recruiter)
		
select c.Recruiter, 
	c.offered as offered,
	t.dropped as confirm_drop_off_volume,
	round((t.dropped*100.0)/c.offered,2) as drop_off_percentage  
from CTE1 as c join CTE2 as t 
on c.Recruiter = t.Recruiter
order by drop_off_percentage desc;

-- Findings:
-- 1. Recruiter-level drop-off rates vary significantly, with the
--    top five recruiters ranging from 32.56% to 41.66% versus
--    the 24.46% overall baseline.
--
-- Business Implications:
-- 1. Recruiter appears to be a potential driver of Offer → Joining
--    drop-off and warrants further investigation.


-- STEP 5.3 — OFFER → JOINING BY DEPARTMENT
-- Compare Offer → Joining drop-off across departments.

with CTE1 as (Select 
				Department,
				count(*) as offered
			from offer_joining_analysis
			group by Department),

CTE2 as (select 
			Department,
			count(*) as dropped
		from offer_joining_analysis 
		where Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')
		group by Department)
		
select c.Department, 
	c.offered as offered,
	t.dropped as confirm_drop_off_volume,
	round((t.dropped*100.0)/c.offered,2) as drop_off_percentage  
from CTE1 as c join CTE2 as t 
on c.Department = t.Department
order by drop_off_percentage desc;

-- Findings:
-- 1. Department-level drop-off rates vary notably, ranging from
--    19.74% to 31.18% versus the 24.46% overall baseline.
--
-- Business Implications:
-- 1. Department appears to be a potential driver of Offer → Joining
--    drop-off, with Human Resources and Operations showing the highest
--    drop-off rates.


-- STEP 5.4 — OFFER → JOINING BY LOCATION
-- Compare Offer → Joining drop-off across locations.

with CTE1 as (Select 
				Location,
				count(*) as offered
			from offer_joining_analysis
			group by Location),

CTE2 as (select 
			Location,
			count(*) as dropped
		from offer_joining_analysis 
		where Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')
		group by Location)
		
select c.Location, 
	c.offered as offered,
	t.dropped as confirm_drop_off_volume,
	round((t.dropped*100.0)/c.offered,2) as drop_off_percentage  
from CTE1 as c join CTE2 as t 
on c.Location = t.Location
order by drop_off_percentage desc;

-- Findings:
-- 1. Location-level drop-off rates vary significantly, ranging from
--    14.35% to 37.62% versus the 24.46% overall baseline.
--
-- Business Implications:
-- 1. Location appears to be a significant driver of Offer → Joining
--    drop-off, with Guwahati, Indore, and Surat showing the highest rates.


-- STEP 5.5 — OFFER → JOINING BY ROLE
-- Compare Offer → Joining drop-off across roles.

with CTE1 as (Select 
				role,
				count(*) as offered
			from offer_joining_analysis
			group by role),

CTE2 as (select 
			role,
			count(*) as dropped
		from offer_joining_analysis 
		where Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')
		group by role)
		
select c.role, 
	c.offered as offered,
	t.dropped as confirm_drop_off_volume,
	round((t.dropped*100.0)/c.offered,2) as drop_off_percentage  
from CTE1 as c join CTE2 as t 
on c.role = t.role
order by drop_off_percentage desc;

-- Findings:
-- Role-level drop-off rates vary notably, ranging from 18.90% to 32.98% versus the 24.46% baseline.
-- Operations Executive (32.98%), HR Recruiter (31.74%), Field Executive (30.86%), and Recruitment Coordinator (30.77%)
-- show the highest offer-to-joining drop-off rates.

-- Business Implication:
-- Role appears to be a potential driver of offer-to-joining drop-off, with Operations Executive, HR Recruiter,
-- Field Executive, and Recruitment Coordinator showing substantially higher drop-off than the overall baseline.
-- These roles should be prioritized for a later deep dive to understand the underlying reasons for the drop-off.




-- ============================================================
-- Step 6 — Analyze Recruitment Speed and Time to Fill
--
-- Purpose:
-- Analyze recruitment speed by measuring median time to fill
-- and median time between consecutive recruitment stages.
--
-- ============================================================

create view recruitment_speed as 
	Select Candidate_ID, 
		Interview_Status, 
		Final_Status,
		Offer_Date,
		Joining_Date,
		Joining_Status,
		Application_Date,
		Interview_Date
	from interview ;


WITH CTE1 AS (
		    SELECT
		        Candidate_ID,
		        Interview_Date - Application_Date AS days_to_interview
		    FROM recruitment_speed
		    WHERE Interview_Status = 'Completed'
),
CTE2 AS (
		    SELECT
		        Candidate_ID,
		        Offer_Date - Interview_Date AS days_to_offer
		    FROM recruitment_speed
		    WHERE Interview_Status = 'Completed'
				and Offer_Date is not null 
),
CTE3 AS (
		    SELECT
		        Candidate_ID,
		        Joining_Date - Offer_Date AS days_to_join
		    FROM recruitment_speed
		    WHERE Interview_Status = 'Completed'
				and Offer_Date is not null
				and Joining_Status = 'Joined'
)

SELECT
	 1 as Stage_order,
	 'Application → Interview' AS transition,
	 PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY days_to_interview) AS median_days
FROM CTE1

union all

SELECT 2,
	'Selection → Offer' AS transition,
	 PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY days_to_offer) AS median_days
FROM CTE2	

union all
 
SELECT 3,
	'Offer → Joining' AS transition,
	 PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY days_to_join) AS median_days
FROM CTE3
order by stage_order


-- Findings:
-- 1. Application → Interview: 6 days median.
-- 2. Selection → Offer: 1 day median.
-- 3. Offer → Joining: 9 days median.
--
-- Business Implications:
-- 1. Recruitment stages are completed relatively quickly.
-- 2. Drop-off, rather than processing time, is the key concern.


WITH CTE AS (
		    SELECT
		        Candidate_ID,
		        Joining_Date - Application_Date AS days_to_hire
		    FROM recruitment_speed
		    WHERE Joining_Status = 'Joined'
				and Joining_Date is not null
)
select 'Application → Joining' AS transition,
	    PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY days_to_hire) AS median_overall_days
FROM CTE

-- Findings:
-- 1. Median overall time-to-fill is 16 days.
-- 2. This is 29 days below the 45-day target.
--
-- Business Implications:
-- 1. Hiring speed is not the primary issue.
-- 2. Candidate drop-off is the key concern.





-- =====================================================================
-- STEP 7: DEEP DIVE — OFFER → JOINING DROP-OFF
-- =====================================================================

-- Analyze high-impact combinations of recruiter, department, location and role.

	Create view Deep_Dive_analysis as 
	Select i.Candidate_ID, 
		i.Application_Source as source, 
		i.Offer_Date,
		i.Joining_Status,
		i.Recruiter,
		r.Job_ID,
		r.Position as role,
		r.Department, 
		r.Employment_Type,
		r.Location
	from interview as i
	left join requisition as r
	on i.Job_ID = r.Job_ID
	where i.Offer_Date is not null
	and i.Recruiter in ('Ishita Iyer','Sai Desai','Yash Pandey','Yash Singh','Abhishek Rawat')
	and r.Department in ('Operations','Mobility','Human Resources','Logistics','Supply Chain')
	and r.Location in ('Guwahati','Indore','Surat')
	and r.Position in ('Field Executive','Bike Delivery Partner','Cab Driver')
	;


with CTE1 as (Select 
				Recruiter,
				Department,
				Location,
				role,
				count(distinct(Candidate_ID)) as offered
			from Deep_Dive_analysis
			group by Recruiter,Department,Location,role
),
CTE2 as (select 
			Recruiter,
			Department,
			Location,
			role,
			count(distinct(Candidate_ID)) as dropped
		from Deep_Dive_analysis 
		where Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')
		group by Recruiter,Department,Location,role
),
CTE3 as (select 
		'Offer → Joining' AS transition,
		c.Recruiter,
		c.Department,
		c.Location,
		c.role,
		c.offered as offered,
		t.dropped as confirm_drop_off_volume,
		round((t.dropped*100.0)/c.offered,2) as drop_off_percentage  
	from CTE1 AS c
	JOIN CTE2 AS t
	    ON c.Recruiter = t.Recruiter
	    AND c.Department = t.Department
	    AND c.Location = t.Location
	    AND c.Role = t.Role
	order by c.Recruiter,c.Department,c.Location, drop_off_percentage desc
)

Select * from CTE3 
where confirm_drop_off_volume >= 30
	AND offered >= 100
	AND drop_off_percentage > 24.46;
		 
-- Operations + Guwahati + Field Executive
-- Compare Abhishek/Yash recruiter-level performance
-- against the overall Operations + Guwahati + Field Executive baseline.

-- Mobility + Surat + Cab Driver
-- Compare Ishita's recruiter-level performance
-- against the overall Mobility + Surat + Cab Driver baseline.

	create view Deep_Dive_analysis_2 as 
	Select i.Candidate_ID, 
		i.Application_Source as source, 
		i.Offer_Date,
		i.Joining_Status,
		i.Recruiter,
		r.Job_ID,
		r.Position as role,
		r.Department, 
		r.Employment_Type,
		r.Location
	from interview as i
	left join requisition as r
	on i.Job_ID = r.Job_ID
	where i.Offer_Date is not null
	and r.Department in ('Operations','Mobility')
	and r.Location in ('Guwahati','Surat')
	and r.Position in ('Field Executive','Cab Driver');
	

create view Deep_Dive_analysis_Final as		
	with CTE1 as (Select 
					Recruiter,
					Department,
					Location,
					role,
					count(distinct(Candidate_ID)) as offered
				from Deep_Dive_analysis_2
				group by Recruiter,Department,Location,role
	),
	CTE2 as (select 
				Recruiter,
				Department,
				Location,
				role,
				count(distinct(Candidate_ID)) as dropped
			from Deep_Dive_analysis_2 
			where Joining_Status in ('Canceled','No Show','Offer Declined','Rejected')
			group by Recruiter,Department,Location,role
	)
	
			select 'Offer → Joining' AS transition,
			c.Recruiter,
			c.Department,
			c.Location,
			c.role,
			c.offered as offered,
			t.dropped as confirm_drop_off_volume,
			round((t.dropped*100.0)/c.offered,2) as drop_off_percentage  
			from CTE1 AS c
			JOIN CTE2 AS t
			    ON c.Recruiter = t.Recruiter
			    AND c.Department = t.Department
			    AND c.Location = t.Location
			    AND c.Role = t.Role
			order by c.Recruiter,c.Department,c.Location, drop_off_percentage desc;

Select * from Deep_Dive_analysis_Final 
where  Department = 'Operations'
	and location = 'Guwahati'
	and role = 'Field Executive';


Select * from Deep_Dive_analysis_Final 
where  Department = 'Mobility'
	and location = 'Surat'
	and role = 'Cab Driver';

-- Findings:
-- Operations + Guwahati + Field Executive shows a significant
-- recruiter-level performance gap, with Abhishek Rawat at 61.15%
-- drop-off compared with Yash Singh at 34.95%.
-- Mobility + Surat + Cab Driver shows a high concentration of
-- hiring volume with Ishita Iyer, with 939 offers and 575 confirmed drop-offs.

-- Business Implications:
-- Investigate Abhishek Rawat's recruitment process and identify
-- practices from better-performing recruiters that can be replicated.
-- Review Ishita Iyer's workload and capacity, and consider
-- redistributing high-volume Cab Driver hiring if required.
-- Overall, the deep dive indicates that recruiter performance
-- and workload are stronger contributors than the underlying segment.