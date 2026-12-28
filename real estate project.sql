create database bj;
use bj;
create table real_estate(
	    Serial_Number bigint,
        List_Year int,
        Date_Recorded date, 
        Town varchar(50),
        Address	varchar(100),
        Assessed_Value bigint,	
        Sale_Amount bigint,
        Sales_Ratio decimal(20,15),
        Property_Type varchar(20),	
        Residential_Type varchar(20),
        Years_until_sold int,	
        year int,	
        month int
);
show tables;

SHOW VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE
'C:/Users/DELL/Downloads/PYTHON/Real Estate Analysis.csv'
INTO TABLE bj.real_estate
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Data cleaning --
-- Check duplicate rows
select Serial_Number, count(*) as duplicate_count
from bj.real_estate
group by Serial_Number
having count(*) > 0;

-- Check Null values
select 
   sum(Serial_number is null) as null_serial_number,
   sum(List_Year is null) as null_list_year,
   sum(Date_Recorded is null) as null_date_recorded, 
   sum(Town is null) as null_town,
   sum(Address is null) as null_address,
   sum(Assessed_Value is null) as null_assessed_value,	
   sum(Sale_Amount is null) as null_sale_Amount,
   sum(Sales_Ratio is null) as null_sales_ratio,
   sum(Property_Type is null) as null_property_type,	
   sum(Residential_Type is null) as null_residential_type,
   sum(Years_until_sold is null) as null_years_until_sold,	
   sum(year is null) as null_year ,	
   sum(month is null) as null_month 
from bj.real_estate;			

set sql_safe_updates=0;

-- Check Null values
select * from bj.real_estate
where Town is null or
Address is null or
Sale_Amount is null or
Property_Type is null;

-- Fill null values
update bj.real_estate
set  month=month(Date_Recorded)
where month is null and Date_Recorded is not null;

-- Check incorrect values
select * from bj.real_estate
where Assessed_Value < 0 or
Sale_Amount < 0 or
Sales_Ratio < 0 or
Years_until_sold < 0;

-- Identifying Invalid Year and Month Values
select * from bj.real_estate
where year not between 1900 and 2026
or month not between 1 and 12;

-- Check blank values
select * from bj.real_estate
where Town='' 
or Property_Type=''
or Residential_Type=''
or Address='';

-- Check final row count
select count(*) as final_total_row from bj.real_estate;

-- KPI   Analysis--
-- Total sale amount 
select sum(Sale_Amount) as total_Sale_Amount from bj.real_estate;

-- Total Assessed value
select sum(Assessed_Value) as total_assessed_value from bj.real_estate;

-- Total Serial number
select count(distinct(Serial_Number)) as total_serial_nnumber from bj.real_estate;

-- average Sales Ratio
select avg(Sales_Ratio) as avg_sales_ratio from bj.real_estate;

-- average year until sold
select avg(Years_Until_Sold) as avg_years_until_sold from bj.real_estate;

-- Calculated ratio
select sum(Assessed_value) / sum(Sale_Amount) *100 as Calculated_ratio from bj.real_estate;

-- price difference
select sum(Assessed_Value) - sum(Sale_Amount) as price_difference from bj.real_estate;

-- Data exploration --
-- Check total records
select count(*) from bj.real_estate;

-- Table structure overview
describe bj.real_estate;

-- View sample record
select * from bj.real_estate limit 10;

-- Check unique town
select count(distinct(Town)) as total_town from bj.real_estate;

-- Check Property type
select distinct(Property_Type) as total_property_type from bj.real_estate;

-- Check Residential type
select distinct(Residential_TYpe) as total_residential_type from bj.real_estate;

-- Yearly Analysis
select year,count(*) as total_sales from bj.real_estate
group by year
order by year desc;

-- Property type Analysis
select Property_Type,count(*) as total_property_type from bj.real_estate
group by Property_Type
order by total_property_type desc;

-- Residential type
select Residential_Type,count(*) as total_residential_type from bj.real_estate
group by Residential_Type
order by total_residential_type desc;

-- Town wise Analysis
select Town,count(*) as total_Sales from bj.real_estate
group by Town
order by total_sales desc;

-- Sale Amount Analysis
select 
     min(Sale_Amount) as Minimum_Amount,
     max(Sale_Amount) as Maximum_Amount,
     avg(Sale_Amount) as Average_Amount,
     sum(Sale_Amount) as total_Sale_Amount
from bj.real_estate;

-- Average sales by property type
select Property_Type,
count(*) as total_property_type,
round(avg(Sale_Amount),2) as average_sale from bj.real_estate
group by Property_Type
order by total_property_type desc;

-- average sales by Residential type 
select Residential_Type,
count(*) as total_residential_type,
round(avg(Sale_Amount),2) as average_sale from bj.real_estate
group by Residential_Type
order by total_residential_type desc;

-- Monthly sales Analysis
select month,
count(*) as total_Sales,
round(avg(Sale_Amount),2) as average_Sales from bj.real_estate
group by month
order by month desc;

-- Sales ratio analysis
select Property_Type,
round(avg(Sales_Ratio),2) as Average_sales_ratio from bj.real_estate
group by Property_Type
order by Average_sales_ratio desc;

-- Category Analysis --
-- sale samount by property type
select Property_Type,sum(Sale_Amount) as sale_amount_by_property_type from bj.real_estate
group by Property_Type
order by sale_amount_by_property_type desc;

-- Assessed value by property type
select Property_Type,sum(Assessed_Value) as assessed_value_by_property_type from bj.real_estate
group by Property_Type
order by assessed_value_by_property_type desc;

-- calculated ratio property type wise
select Property_Type,
   sum(Assessed_Value) as total_assessed_vales,
   sum(Sale_Amount) as total_sale_amount,
   sum(Assessed_Value)/sum(Sale_Amount) * 100 as calculate_ratio from bj.real_estate
group by Property_Type
order by calculate_ratio desc;

-- property type wise sale amount
select Town,
case 
  when Sale_Amount < 10000000 then 'low'
  when sale_Amount < 35000000 then 'medium'
  else 'high'
end as price_category,
count(*) total_properties,
sum(Sale_Amount) as total_Sale_Amount
from bj.real_estate
group by Town,price_category
order by total_Sale_Amount desc; 

-- average sale amount with highest property sales
select
   Serial_Number,Town,Property_Type,Sale_Amount from bj.real_estate where Sale_Amount > 
(select avg(Sale_Amount) from bj.real_estate
);   

-- price difference segments
select Serial_Number,price_difference,
case
  when price_difference >= 0 then 'sold below assessed value'
  when price_difference =0 then 'equal value'
  else 'sold above assessed value'
  end as
  price_difference_segments from
  (select Serial_Number,
  Assessed_Value-Sale_Amount as price_difference from bj.real_estate
  ) as price_date;
  
-- price difference segments wise serial number,assessed value,sale amount
select 
    case
       when price_difference > 0 then 'sold below assessed value'
       when price_difference = 0 then 'equal value'
       when price_difference < 0 then 'sold above assessed value'
       else 'unknown'
   end as price_difference_Segments,
   count(*) as total_properties,
   sum(total_assessed_value) as total_assessed_value,
   sum(total_Sale_Amount) as total_Sale_Amount from
(select 
            Serial_number,
            Assessed_Value as total_assessed_value,
            Sale_Amount as total_sale_amount,
            Assessed_Value - Sale_Amount as price_difference
       from bj.real_estate
) as price_data group by price_difference_Segments order by total_sale_amount desc;
      
-- Rank of property type on basic of sale amount
select Property_type,sum(Sale_Amount) as total_sale_amount,
rank()
over (order by sum(Sale_Amount) desc) as property_type_rank from bj.real_estate
group by Property_Type;

-- Rank of property type on basic of assessed value
select Property_Type,sum(Assessed_Value) as total_assessed_value,
rank()
over (order by sum(Assessed_Value)desc) 
as property_Type_rank from bj.real_estate
group by Property_Type;

-- Rank of property type on basic of sale amount in their residential type
select Property_Type,Residential_Type,sum(Sale_Amount) as total_sale_Amount,
rank()
over (partition by Residential_Type order by sum(Sale_Amount)desc)
as property_type_rank from bj.real_estate
group by Property_Type,Residential_Type;

--  Rank of property type on basic of assessed value in their residential type
select Property_Type,Residential_Type,sum(Assessed_Value) as total_assessed_value,
rank()
over (partition by Residential_Type order by sum(Assessed_Value)desc)
as property_type_rank from bj.real_estate
group by Property_Type,Residential_Type;

-- town wise total sales and average sales
with town_analysis as(
select 
   Town,
   count(*) total_properties,
   sum(Sale_Amount) as total_sale_amount,
   avg(SAle_Amount) as average_Sale_amount
from bj.real_estate
group by Town   
) 
select * from town_analysis order by total_properties desc; 

-- top 5 property type in each residential type
with ranked_property_type as(
select Residential_Type,Property_Type,sum(Sale_Amount) as total_sale_Amount,
rank()
over (partition by Residential_Type order by sum(Sale_Amount)desc)
as residential_type_rank 
from bj.real_estate
group by Residential_Type,Property_Type)
select * from ranked_property_type 
where residential_type_rank <=5;

