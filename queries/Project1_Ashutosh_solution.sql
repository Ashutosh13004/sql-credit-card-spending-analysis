
--1- write a query to print top 5 cities with highest spends and their percentage contribution of total credit card spends 

--1st mehode Using CTE

with cte as(
select city,sum(amount) as total_spend 
from credit_card_transcations
group by city 
)
,total_spent as (select sum(cast(amount as bigint)) as total_amaount 
from credit_card_transcations
)
select top 5 cte.*,round(total_spend*1.0/total_amaount *100,2)  as percentage_contribution
from cte inner join total_spent on 1=1
order by total_spend desc

--2nd mehode

select 
    top 5 city,
    sum(amount) AS total_spend,
    round(sum(amount) * 1.0 / (select sum(cast(amount as bigint)) from credit_card_transcations) * 100 ,2)as percentage_contribution
from credit_card_transcations
group by  city

order by total_spend desc

--2- write a query to print highest spend month and amount spent in that month for each card type

with cte as (
select card_type,datepart (month,transaction_date) as mt , datepart (year,transaction_date) as yt, sum(amount) as total_spend
from credit_card_transcations
group by card_type,datepart (month,transaction_date) ,datepart (year,transaction_date) 
)
select * from (
select *,rank() over (partition by card_type order by total_spend desc) as rn
from cte 
)A
where rn =1


--3- write a query to print the transaction details(all columns from the table) for each card type when
--it reaches a cumulative of 1000000 total spends(We should have 4 rows in the o/p one for each card type)

with cte as(
select * ,sum(amount) over (partition by card_type order by transaction_date, transaction_id) as total_spend 
from credit_card_transcations
)
select * from 
(select * ,rank() over (partition by card_type order by total_spend) as rn
from cte 
where total_spend>=1000000)a
where rn =1


--4- write a query to find city which had lowest percentage spend for gold card type

with cte as (
select city,card_type,sum(amount) as amount,
sum(case when card_type='gold' then amount end) as gold_amount
from credit_card_transcations
group by city,card_type
)
select top 1 city ,sum(gold_amount)*1.0/sum(amount) as gold_ratio
from cte 
group by city
having sum(gold_amount) is not  null
order by gold_ratio

--5- write a query to print 3 columns:  city, highest_expense_type , lowest_expense_type (example format : Delhi , bills, Fuel)

with cte as (
select city ,exp_type ,sum(amount) as total_amount 
from credit_card_transcations
group by city ,exp_type 
)
select city , max(case when rn_asc=1 then exp_type end) as lowest_exp_type,
max(case when rn_desc=1 then exp_type end) as highest_exp_type 
from
(
select *,rank() over(partition by city order by total_amount desc) as rn_desc,
rank() over(partition by city order by total_amount asc) as rn_asc
from cte )A
group by  city


--6- write a query to find percentage contribution of spends by females for each expense type

select exp_type , sum(case when gender='F' then amount else 0 end)*1.0/sum(amount) as female_percentage_contribution
from credit_card_transcations
group by exp_type
order by female_percentage_contribution desc



--7- which card and expense type combination saw highest month over month growth in Jan-2014

with cte as (
select card_type,exp_type,datepart(year,transaction_date) as yt,datepart(month,transaction_date)as mt,sum(amount) as total_amount
from credit_card_transcations
group by card_type,exp_type,datepart(year,transaction_date) ,datepart(month,transaction_date)
)
select top 1 *,(total_amount-prev_month_spend) as mom_grouth
from
(select *,lag(total_amount,1) over(partition by card_type,exp_type order by yt,mt) as prev_month_spend
from cte)A
where prev_month_spend is not null and yt=2014 and mt=1
order by mom_grouth desc


--8- during weekends which city has highest total spend to total no of transcations ratio 

select top 1 city ,sum(amount)*1.0/count(*) as ratio 
from credit_card_transcations
where datepart(weekday,transaction_date) in (1,7)
group by city
order by ratio desc




--9- which city took least number of days to reach its 500th transaction after the first transaction in that city
with cte as (
select * ,ROW_NUMBER() over (partition by city order by transaction_date,transaction_id) as rn
from credit_card_transcations)
select top 1 city,DATEDIFF(day,min(transaction_date),max(transaction_date)) as datdiff1
from cte 
where rn =1 or rn =500
group by city
having count(1)=2
order by datdiff1




