-- =============================================================
-- HEALTHCARE STAFFING ANALYTICS | PIPELINE BOTTLENECK ANALYSIS
-- =============================================================
-- OBJECTIVE: Unplaced submission review, status mix, pending candidate submissions and client/job-level bottleneck analysis.
-- NOTE: Original SQL statements are retained in their supplied order.
-- Review comments explain intent; no query logic has been silently rewritten.

-- PURPOSE: Identify submissions that do not yet have a placement record
-- and count the associated interview records to review the open pipeline.
select * from interviews;
select S.Submission_id, S.Candidate_id,J.Job_id, 
Submission_Status, count(I.Submission_id) as Interview_Count
from Submissions S
Left Join Job_Orders J on J.Job_id=S.Job_id
Left Join Interviews I on I.Submission_id=S.Submission_id 
Left Join Placements P on P.Submission_id=S.Submission_id
where  P.Placement_ID IS NULL
group by S.Submission_id, S.Candidate_id,J.Job_id, 
Submission_Status;

-- PURPOSE: Identify candidates with submissions currently in Submitted
-- or Interview status, exclude submissions that already have placements,
-- and measure interview activity for each pending submission.
select count(case when submission_status='Submitted' then 1 end) as 'Submitted_count',
       Round(100*count(case when submission_status='Submitted' then 1 end)/count(submission_id),2) as 'Submitted_Contribution',
	   count(case when submission_status='Interview' then 1 end) as 'Interview_count',
 Round(100*count(case when submission_status='Interview' then 1 end)/count(submission_id),2) as 'Interview_Contribution',     
       count(case when submission_status='Rejected' then 1 end) as 'Rejection_count',
Round(100*count(case when submission_status='Rejected' then 1 end)/count(submission_id),2) as 'Rejection_Contribution',       
count(case when submission_status='Placed' then 1 end) as 'Placed_count',
Round(100*count(case when submission_status='Placed' then 1 end)/count(submission_id),2) as 'Placed_Contribution',
count(case when submission_status='Withdrawn' then 1 end) as 'Withdrawn_count',
Round(100*count(case when submission_status='Withdrawn' then 1 end)/count(submission_id),2) as 'Withdrawn_Contribution'      
From Submissions;

-- PURPOSE: Identify candidates with pending submissions (Submitted or Interview status)
-- who have not yet been placed, and count the interview records associated with each submission.
select C.Candidate_id, C.Candidate_Name, S.Submission_id, S.job_id, S.Submission_Status,
count(I.submission_id) as 'Interview_count'
From Submissions S
Join Candidates C on C.Candidate_id=S.Candidate_id
Left Join Interviews I on I.submission_id=S.Submission_id 
Left Join Placements P on P.submission_id=S.Submission_id
where Submission_status in ('Interview','Submitted') and P.Submission_id is Null
group by C.Candidate_id, C.Candidate_Name, S.Submission_id, S.job_id, S.Submission_Status;

-- PURPOSE: Identify which clients and job orders have the highest number
-- of pending submissions and review their interview activity to locate
-- potential recruitment pipeline bottlenecks.
select C.Client_id, C.Client_name,J.Job_Title,J.job_id, 
count(distinct S.submission_id) as 'Pending_Submissions',
count(I.submission_id) as 'Interview_count'
From Submissions S
Join Job_orders J on J.job_id=S.Job_id
Join Client C on C.Client_id=J.client_id
Left Join Interviews I on I.submission_id=S.Submission_id 
Left Join Placements P on P.submission_id=S.Submission_id
where Submission_status in ('Interview','Submitted') and P.submission_id is NULL
group by C.Client_id, C.Client_name,J.Job_Title,J.job_id;
