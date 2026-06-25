create database employee_attrition;
use employee_attrition;

-- 1. View the first 10 records from the table. 
select * from hr_emp_attrition limit 10;

-- 2. Find the total number of employees in the company.
select count(*) from hr_emp_attrition;

-- 3. List all unique departments. 
select distinct(Department) from hr_emp_attrition;

-- 4. Show how many employees have left the company and how many are still working.
select Attrition,count(*) as total_emp from hr_emp_attrition group by attrition;

-- 5. Retrieve the list of employees who work overtime. 
select * from hr_emp_attrition where overtime = 'Yes';
select count(*) from hr_emp_attrition where overtime = 'Yes';

-- 6. Find the average monthly income of all employees. 
select avg(monthlyincome) from hr_emp_attrition;

-- 7. Identify employees whose number of companies worked is missing (NULL). 
select * from hr_emp_attrition where numcompaniesworked = 0;
select count(*) from hr_emp_attrition where numcompaniesworked = 0;

-- 8. Find the employee(s) with the maximum monthly income. 
select * from hr_emp_attrition where monthlyincome = (select max(monthlyincome) from hr_emp_attrition);

-- 9. Count the number of employees by gender. 
select gender, count(*) as total_emp from hr_emp_attrition group by gender;

-- 10. List all employees who have just joined (YearsAtCompany = 0). 
select * from hr_emp_attrition where yearsatcompany = 0;

-- 11. Calculate the attrition rate (%) by department. 
select department,
        round(sum(case
		when attrition = 'Yes' then 1 else 0 end
        )*100/count(*),2) as attrition_rate 
from hr_emp_attrition
group by department;

-- 12. List the top 10 employees with the highest total working years. 
select  totalworkingyears,department from hr_emp_attrition order by totalworkingyears desc limit 10;

-- 13. Group employees into tenure categories (<1yr, 1–3yr, 4–6yr, 7+yr) and count employees in each. 
select
	case
		when yearsatcompany > 1 then '<1yr'
        when yearsatcompany between 1 and 2 then '1-3yr'
        when yearsatcompany between 4 and 6 then '4-6yr'
		else '7+yr'
	end as Tenure_category,
    count(*) as emp_count
from hr_emp_attrition
group by Tenure_category;

-- 14. Find the average monthly income by job level and attrition status. 
select attrition,joblevel,
round(avg(monthlyincome),2) as avg_income
from hr_emp_attrition
group by joblevel, attrition;

-- 15. Identify the top 5 job roles with the highest number of employees who left. 
select jobrole,count(*) as emp_left from hr_emp_attrition
 where attrition = 'Yes' group by jobrole
 order by emp_left desc limit 5;
 
 -- 16. List employees who left the company within their first year. 
 select jobrole,yearsatcompany from hr_emp_attrition 
 where attrition = 'Yes' and yearsatcompany <= 1;
  select count(*) from hr_emp_attrition 
 where attrition = 'Yes' and yearsatcompany <= 1;
 
 -- 17. Determine the median monthly income of all employees. 
 -- 18. Calculate each employee’s approximate new monthly compensation after applying their salary hike percentage. 
 select monthlyincome,percentsalaryhike,
 round(monthlyincome + (monthlyincome * percentsalaryhike / 100),2) as new_salary
 from hr_emp_attrition;
 
 -- 19. Count employees grouped by overtime status and attrition. 
 select overtime,attrition,count(*) as total_emp from hr_emp_attrition
 group by overtime,attrition;
 
 -- 20. Display the top 10 employees who attended the most training sessions last year. 
 select employeenumber,trainingtimeslastyear
 from hr_emp_attrition
 order by trainingtimeslastyear desc
 limit 10;
 
 -- 21. Rank employees by total working years (most experienced = rank 1). 
 select totalworkingyears,
 rank() over(order by totalworkingyears desc) as emp_rank
 from hr_emp_attrition;
 
 -- 22. For each department, find employees whose monthly income is in the top 25% of that department. 
 select department, monthlyincome from (select *,
						ntile(4) over(partition by department order by monthlyincome desc) as Income_Quaratile
				from hr_emp_attrition) t
where Income_Quaratile = 1;

-- 23. Divide employees into 10 income deciles and find attrition rate for each decile. 
select income_decile,
		round(sum(case
					when attrition = 'Yes' then 1 else 0 end)*100/count(*),2
        ) as attrition_rate
	from (select * , ntile(10) over(order by monthlyincome desc) as income_decile
			from hr_emp_attrition
		) t
group by income_decile
order by income_decile;

-- 24. Create a simple risk score based on tenure, performance, overtime, and work-life balance — and list the top 50 high-risk employees.
select employeenumber,jobrole,department,yearsatcompany,performancerating,overtime,worklifebalance,
      ( case 
			when yearsatcompany >2 then 3
            when yearsatcompany between 2 and 5 then 2
            else 1
		end
        +
		case
			when performancerating <=2 then 3
            when performancerating = 3 then 2
            else 1
		end
        + 
        case
         when overtime = 'Yes' then 3
         else 1
		end
        +
        case
			when worklifebalance = 1 then 3
            when worklifebalance = 2 then 2
            else 1
		end
	) as Risk_score
    from hr_emp_attrition
    order by Risk_score desc
    limit 50;
    
-- 25. Create a summary view showing, for each department and job level: total employees, number of leavers, attrition rate, and average monthly income.
create view department_joblevel_summary as
select department,joblevel,count(*) as total_emp,
sum(case
		when attrition ='Yes' then 1 else 0 
	end) as Num_of_leavers,
round(
sum(case
		when attrition = 'Yes' then 1 else 0
	end)*100/count(*),2
) as attrition_rate,
round(avg(monthlyincome),2) as avg_monthly_income
from hr_emp_attrition
group by department,joblevel;

select * from department_joblevel_summary;