create database bj;
use bj;

create table real_estate(
	    Serial_Number int,
        List_Year int,
        Date_Recorded date, 
        Town varchar(20),
        Address	varchar(20),
        Assessed_Value int,	
        Sale_Amount int,
        Sales_Ratio decimal(10,2),
        Property_Type varchar(20),	
        Residential_Type varchar(20),
        Years_until_sold int,	
        year int,	
        month int
);
