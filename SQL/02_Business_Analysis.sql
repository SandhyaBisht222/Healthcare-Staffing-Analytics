-- =============================================================
-- HEALTHCARE STAFFING ANALYTICS | BUSINESS ANALYSIS
-- =============================================================
-- OBJECTIVE: Pipeline categorisation, interview conversion, rejection/withdrawal, pipeline distribution, placement conversion, revenue, profitability and contribution analysis.
-- NOTE: Original SQL statements are retained in their supplied order.
-- Review comments explain intent; no query logic has been silently rewritten.

-- PURPOSE: Calculate the percentage of total submissions in each pipeline category:
-- In Progress, Successful and Unsuccessful.
With SubCategory as(select  
count(S.submission_id) as Total_Submissions,
    case when S.submission_status='Interview' then 'In Progress'
		 when S.submission_status='Placed' then 'Successful'
         when S.submission_status='Rejected' then 'Unsuccessful'
		 when S.submission_status='Submitted' then 'In Progress'
         else 'Unsuccessful' end as Pipeline_Category
from Submissions S
group by Pipeline_Category
order by Pipeline_Category)
select Pipeline_Category, Round
(100*sum(Total_Submissions)/(select count(submission_id) from submissions),2) 
as Percentage_of_Total
from SubCategory SC
group by SC.Pipeline_Category;

-- PURPOSE: Count submissions by individual status to understand the current recruitment pipeline distribution.
SELECT
    Submission_Status,
    COUNT(*) AS Total
FROM Submissions
GROUP BY Submission_Status;

-- PURPOSE: Calculate the overall percentage of unique submissions that progressed to at least one interview.
select count(distinct S.Submission_id) as Total_submissions,count(distinct I.Submission_id) as Total_Interviews,
Round(
       100* count(distinct i.Submission_id)/count(distinct S.Submission_id),2
       ) as SubmissionToInterview_Conversion
from Submissions S
Left Join Interviews I on S.Submission_id=I.Submission_id;       

-- PURPOSE: Compare client-wise interview conversion by calculating the percentage of unique submissions
-- that received at least one interview for each client.
SELECT
    C.Client_Name,
    COUNT(DISTINCT S.Submission_ID) AS Total_Submissions,
    COUNT(DISTINCT I.Submission_ID) AS Interviewed_Submissions,
    ROUND(
        COUNT(DISTINCT I.Submission_ID) * 100.0 /
        COUNT(DISTINCT S.Submission_ID), 2
    ) AS Interview_Conversion_Rate
FROM Client C
JOIN Job_Orders J
    ON C.Client_ID = J.Client_ID
JOIN Submissions S
    ON J.Job_ID = S.Job_ID
LEFT JOIN Interviews I
    ON S.Submission_ID = I.Submission_ID
GROUP BY C.Client_ID, C.Client_Name
ORDER BY Interview_Conversion_Rate DESC;

-- PURPOSE: Evaluate recruiter performance by calculating the percentage of their unique submissions
-- that progressed to at least one interview.
select R.Recruiter_id, R.Recruiter_name, count(distinct S.Submission_id) as Total_submissions,
count(distinct I.Submission_id) as Total_interview,
Round(
    100*count(distinct I.Submission_id)/count(distinct S.Submission_id),2
)as SubmissionToInterview_conversion
From Recruiters R
Left Join Submissions S on S.recruiter_id=R.recruiter_id
LEFT JOIN Interviews I
    ON I.Submission_ID = S.Submission_ID
group by R.Recruiter_id, R.Recruiter_name;

-- PURPOSE: Identify rejected and withdrawn submissions and the recruiters responsible for them.
select R.Recruiter_name, S.Submission_status
from Recruiters R
Join Submissions S on S.Recruiter_id=R.Recruiter_id
where S.Submission_status='Rejected' or S.Submission_status='Withdrawn';
select * from submissions;

-- PURPOSE: Review all submission records to inspect candidate applications and their current statuses.
select R.Recruiter_name,  
count( case when S.Submission_status='Withdrawn' then 1 end)  as Total_withdrawn_submissions,
count( case when S.Submission_status='Rejected' then 1 end)  as Total_rejected_submissions,
count(case when S.Submission_status='Withdrawn' or S.Submission_status='Rejected' then 1 end) as Total_Unsuccessful_submissions
From Recruiters R
Join Submissions S on S.Recruiter_id=R.Recruiter_id
Group by R.Recruiter_name;

-- PURPOSE: Calculate the percentage of rejected submissions for each client
-- to identify clients with higher rejection rates.
select C.Client_name, C.Client_id,  
count(S.Submission_id)  as Total_submissions,
count( case when S.Submission_status='Rejected' then 1 end)  as Total_rejected_submissions,
Round(100*
     count( case when S.Submission_status='Rejected' then 1 end)/count(S.submission_id),2
     ) as Rejection_Percentage
From Client C
Join Job_orders J on J.Client_id=C.Client_id
Join Submissions S on S.Job_id=J.Job_id
Group by C.Client_name, C.Client_id;

-- PURPOSE: Calculate the percentage of rejected submissions for each job order
-- to identify roles with higher candidate rejection rates.
select J.Job_id,J.Job_title, count(S.submission_id) as Total_Submissions, 
count( case when submission_status='Rejected' then 1 end) as Rejected_submissions,
round(100*
count( case when submission_status='Rejected' then 1 end)/count(submission_id),2) as Rejection_Percentage
from Job_Orders J
Left Join Submissions S on J.Job_id=S.Job_id
Group by J.Job_id,J.Job_title;

-- PURPOSE: Categorise job-wise submissions as In Progress, Successful or Unsuccessful
-- to identify the recruitment pipeline status and compare progress across job roles.
select J.Job_Title, 
    Case when submission_status= 'Rejected' or submission_status= 'Withdrawn' then 'Unsuccessful'
        when submission_status='Submitted' or submission_status='Interview' then 'In Progress'
        else 'Successful' end as Submission_Status,
        count(S.Submission_id) as Total_submissions
from Job_orders J
Left Join Submissions S on J.Job_id=S.Job_id
Group by J.Job_Title, Submission_Status;

-- PURPOSE: Analyse the number of In Progress, Successful and Unsuccessful submissions
-- associated with each client.
select C.Client_name, 
    Case when submission_status= 'Rejected' or submission_status= 'Withdrawn' then 'Unsuccessful'
        when submission_status='Submitted' or submission_status='Interview' then 'In Progress'
        else 'Successful' end as Pipeline_Category,
        count(S.Submission_id) as Total_submissions
from Client C 
Left Join Job_orders J on J.client_id=C.client_id
Left Join Submissions S on J.Job_id=S.Job_id
Group by C.Client_name, Pipeline_Category;

-- PURPOSE: Analyse each recruiter's submission pipeline by categorising
-- submissions as In Progress, Successful or Unsuccessful.
-- This helps compare recruiter-level pipeline performance and identify
-- where submissions are progressing or failing.
select R.Recruiter_id, R.Recruiter_name,
    Case when submission_status= 'Rejected' or submission_status= 'Withdrawn' then 'Unsuccessful'
        when submission_status='Submitted' or submission_status='Interview' then 'In Progress'
        else 'Successful' end as Pipeline_Category,
        count(S.Submission_id) as Total_submissions
from Recruiters R 
Left Join Submissions S on R.Recruiter_id=S.Recruiter_id
Group by R.Recruiter_id, R.Recruiter_name, Pipeline_Category;

-- PURPOSE: Calculate recruiter-wise placement conversion by comparing
-- the number of successful placements with total candidate submissions.
-- This helps evaluate how effectively each recruiter converts submissions into placements.
select R.Recruiter_id, R.Recruiter_name, count(S.Submission_id) as Total_submissions, count(P.Placement_id) as Total_placements,
  Round(
          100* count(P.placement_id)/Count(S.Submission_id),2
        ) as Placement_Conversion
From Recruiters R
Left Join Submissions S on R.Recruiter_id=S.Recruiter_id
Left Join Placements P on P.submission_id=S.Submission_id
Group by R.Recruiter_id, R.Recruiter_name;

-- PURPOSE: Compare client-wise placement conversion by calculating placements
-- as a percentage of total submissions for each client.
select C.Client_id, C.Client_name, count(S.Submission_id) as Total_submissions, count(P.Placement_id) as Total_placements,
  Round(
          100* count(P.placement_id)/Count(S.Submission_id),2
        ) as Placement_Conversion
From Client C
Join Job_Orders J on J.Client_id=C.Client_id
Left Join Submissions S on J.Job_id=S.Job_id
Left Join Placements P on P.submission_id=S.Submission_id
Group by C.Client_id, C.Client_name;

-- PURPOSE: Evaluate job-wise placement conversion by comparing placements
-- against total submissions for each job order.
Select J.Job_id,J.Job_title, count(S.Submission_id) as otal_Submissions, 
Count(P.Placement_id) as Total_Placements, 
Round(100* Count(P.Placement_id)/Count(S.Submission_id),2
)as Placement_Converstion
from Job_orders J
Left Join Submissions S on J.JOb_id=S.Job_id
Left Join Placements P on P.Submission_id=S.Submission_id
group by J.Job_id,J.Job_title;

-- PURPOSE: Review placement records, including placement status, dates, pay rates and bill rates.
select * from Placements;

-- PURPOSE: Calculate recruiter-wise placements, revenue, cost and gross profit
-- to evaluate financial contribution by recruiter.
select R.Recruiter_id,R.Recruiter_name, count(P.Placement_id) as Total_Placements,
sum(Bill_rate) as Total_revenue, sum(pay_rate) as Total_cost, 
sum(Bill_Rate)-sum(pay_rate) as Gross_Profit
from Recruiters R
Left Join Submissions S on S.Recruiter_id=R.Recruiter_id
Left Join Placements P on P.submission_id=S.submission_id
group by R.Recruiter_id,R.Recruiter_name;

-- PURPOSE: Calculate client-wise placements, revenue, cost and gross profit
-- to evaluate financial contribution by client.
select C.Client_id,C.Client_name, count(P.Placement_id) as Total_Placements,
coalesce(sum(Bill_rate),0) as Total_revenue, coalesce(sum(pay_rate),0) as Total_cost, 
coalesce((sum(Bill_Rate)-sum(pay_rate)),0) as Gross_Profit
from Client C
Left Join Job_Orders J on J.Client_id=C.Client_id
Left Join Submissions S on S.Job_id=J.Job_id
Left Join Placements P on P.submission_id=S.submission_id
group by C.Client_id,C.Client_name;

-- PURPOSE: Calculate job-wise placements, revenue, cost, gross profit and profit margin
-- to identify the financial performance of each job order.
select J.Job_id, J.Job_Title, count(P.Placement_id) as Total_Placements,
coalesce(sum(Bill_rate),0) as Total_revenue, coalesce(sum(pay_rate),0) as Total_cost, 
coalesce((sum(Bill_Rate)-sum(pay_rate)),0) as Gross_Profit, 
Round(100*Coalesce((sum(Bill_Rate)-sum(pay_rate))/(sum(Bill_Rate)),0),2) as Profit_Margin
from Job_Orders J 
Left Join Submissions S on S.Job_id=J.Job_id
Left Join Placements P on P.submission_id=S.submission_id
group by J.Job_id, J.Job_Title;

-- PURPOSE: Calculate overall active placement revenue, cost, gross profit and profit margin
-- to assess the company's financial performance.
select coalesce(sum(bill_rate),0) as Total_Revenue, coalesce(sum(pay_rate),0) as Total_Cost,
coalesce((sum(Bill_Rate)-sum(pay_rate)),0) as Gross_Profit, 
round(coalesce(100*(sum(Bill_Rate)-sum(pay_rate))/sum(Bill_Rate),0),2
) as Profit_Margin, count(P.PLacement_id) as Active_Placements
From Placements P 
where P.Placement_status='Active';

-- PURPOSE: Summarise active placements by month and calculate monthly revenue, cost,
-- gross profit and profit margin.
select date_format(Placement_date,'%M-%Y') as Monthly_Placements,coalesce(sum(bill_rate),0)
as Total_Revenue, coalesce(sum(pay_rate),0) as Total_Cost,
coalesce((sum(Bill_Rate)-sum(pay_rate)),0) as Gross_Profit, 
round(coalesce(100*(sum(Bill_Rate)-sum(pay_rate))/sum(Bill_Rate),0),2
) as Profit_Margin, count(P.PLacement_id) as Active_Placements
From Placements P 
where P.Placement_status='Active'
Group by Monthly_Placements;

-- PURPOSE: Calculate each client's share of total company revenue
-- to identify the clients contributing most to revenue.
Select CLR.Client_Id,Client_Name,Client_Revenue,Total_Comp_Revenue, 
Round(100*client_Revenue/Total_Comp_Revenue) as Revenue_Contribution
From (select C.Client_Id, Client_Name, coalesce(Sum(Bill_rate),0) as Client_Revenue
from Client C
Left Join Job_orders J on J.Client_id=C.Client_id
Left Join Submissions S on S.Job_Id=J.Job_id
Left Join Placements P on P.Submission_ID=S.Submission_id
Group by C.Client_Id, Client_Name)CLR

Cross Join(select coalesce(sum(bill_rate),0) as Total_Comp_Revenue from Placements)CR
Group by CLR.Client_Id,Client_Name,Client_Revenue,Total_Comp_Revenue ;

-- PURPOSE: Calculate each recruiter's share of total company revenue
-- to measure recruiter-wise contribution to overall revenue.
Select RC.Recruiter_Id,RC.Recruiter_Name,Recruiter_Revenue,Total_Comp_Revenue, 
Round(100*(Recruiter_Revenue/Total_Comp_Revenue),2) as Revenue_Contribution
From (select R.Recruiter_Id,R.Recruiter_Name, coalesce(Sum(Bill_rate),0) as Recruiter_Revenue
from Recruiters R
Left Join Submissions S on S.Recruiter_Id=R.Recruiter_id
Left Join Placements P on P.Submission_ID=S.Submission_id
Group by R.Recruiter_Id,R.Recruiter_Name)RC

Cross Join(select coalesce(sum(bill_rate),0) as Total_Comp_Revenue from Placements)CR
Group by RC.Recruiter_Id,RC.Recruiter_Name,Recruiter_Revenue,Total_Comp_Revenue ;

-- PURPOSE: Calculate each job order's share of total company revenue
-- to identify the roles contributing most to revenue.
Select JC.Job_Id, JC.Job_Title,JobWise_Revenue,Total_Comp_Revenue, 
Round(100*(JobWise_Revenue/Total_Comp_Revenue),2) as Revenue_Contribution
From (select J.Job_Id, J.Job_Title, coalesce(Sum(Bill_rate),0) as JobWise_Revenue
from Job_Orders J
Left Join Submissions S on S.Job_Id=J.Job_id
Left Join Placements P on P.Submission_ID=S.Submission_id
Group by J.Job_Id,J.Job_Title)JC

Cross Join(select coalesce(sum(bill_rate),0) as Total_Comp_Revenue from Placements)CR
Group by JC.Job_Id,JC.Job_Title,JobWise_Revenue,Total_Comp_Revenue ;

-- PURPOSE: Calculate each recruiter's percentage contribution to total company gross profit
-- to evaluate recruiter-wise profitability.
select RC.Recruiter_id, RC.Recruiter_name,RC.Recruiter_GrossProfit,CC.Company_GrossProfit,
Round(100*(RC.Recruiter_GrossProfit/CC.Company_GrossProfit),2) as Gross_Profit_Contribution
from(select R.Recruiter_id, R.Recruiter_name, 
Coalesce((sum(bill_rate)-sum(pay_rate)),0) as Recruiter_GrossProfit
from Recruiters R 
Left Join Submissions S on S.Recruiter_id=R.Recruiter_id
Left Join Placements P on P.Submission_id=S.Submission_id
group by R.Recruiter_id, Recruiter_name)RC

Cross Join(select Coalesce((sum(bill_rate)-sum(pay_rate)),0) as Company_GrossProfit
from Placements)CC
Group By RC.Recruiter_id, RC.Recruiter_name,RC.Recruiter_GrossProfit,CC.Company_GrossProfit;

-- PURPOSE: Calculate each client's percentage contribution to total company gross profit
-- to evaluate client-wise profitability.
select CLC.Client_id, CLC.Client_name,CLC.Client_GrossProfit,CC.Company_GrossProfit,
Round(100*(CLC.Client_GrossProfit/CC.Company_GrossProfit),2) as Gross_Profit_Contribution
from(select C.Client_id, C.Client_name, 
Coalesce((sum(bill_rate)-sum(pay_rate)),0) as Client_GrossProfit
from Client C 
Left Join Job_orders J on J.Client_id=C.Client_id 
Left Join Submissions S on S.Job_id=J.Job_id
Left Join Placements P on P.Submission_id=S.Submission_id
group by C.Client_id, C.Client_name)CLC

Cross Join(select Coalesce((sum(bill_rate)-sum(pay_rate)),0) as Company_GrossProfit
from Placements)CC
Group By CLC.Client_id, CLC.Client_name,CLC.Client_GrossProfit,CC.Company_GrossProfit;

-- PURPOSE: Calculate each job order's percentage contribution to total company gross profit
-- to identify the most profitable job orders.
select JC.Job_id, JC.Job_Title,JC.JobWise_GrossProfit,
Round(100*(JC.JobWise_GrossProfit/CC.Company_GrossProfit),2) as Gross_Profit_Contribution
from(select J.Job_id, J.Job_Title, 
Coalesce((sum(bill_rate)-sum(pay_rate)),0) as JobWise_GrossProfit
from Job_orders J 
Left Join Submissions S on S.Job_id=J.Job_id
Left Join Placements P on P.Submission_id=S.Submission_id
group by J.Job_id, J.Job_Title)JC

Cross Join(select Coalesce((sum(bill_rate)-sum(pay_rate)),0) as Company_GrossProfit
from Placements)CC
Group By JC.Job_id, JC.Job_Title,JC.JobWise_GrossProfit,CC.Company_GrossProfit;