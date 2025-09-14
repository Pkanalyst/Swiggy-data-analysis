create table menu(
menu_id text,
r_id text,
f_id text,
cuisine text,
price decimal);

copy menu (menu_id, r_id, f_id,cuisine,price) FROM 'F:\Datasets_New\Swiggy\CSV\menu.csv' 
WITH (FORMAT csv, HEADER true);

select * from menu;



create table food (
f_id text,
item text,
veg_or_non_veg text);

copy food (f_id,item,veg_or_non_veg) FROM 'F:\Datasets_New\Swiggy\CSV\food.csv' 
WITH (FORMAT csv, HEADER true);

select * from food;





create table restaurant(
r_id text,
r_name text,
Country text,
city text,
rating text,
rating_count text,
cuisine text,
r_link text,
address text);

copy restaurant (r_id,r_name,Country,city,rating,rating_count,cuisine,r_link,address) 
FROM 'F:\Datasets_New\Swiggy\CSV\restaurant.csv' WITH (FORMAT csv, HEADER true);


update restaurant
set rating = replace(rating,'--','0');

alter table restaurant 
alter column rating type decimal
using rating::decimal;

select * from restaurant;




create table orders(
order_date text,
sales_qty int,
sales_amount decimal,
currency text,
user_id	text,
r_id text);

copy orders (order_date,sales_qty,sales_amount,currency,user_id,r_id) 
FROM 'F:\Datasets_New\Swiggy\CSV\orders.csv' WITH (FORMAT csv, HEADER true);

alter table orders 
add column n_order_date date ;

update orders
set n_order_date=TO_DATE(order_date, 'mm-dd-YYYY');

select * from orders ;




create table orders_type(
Order_Id text,
Type text);

copy orders_type (Order_Id,Type) 
FROM 'F:\Datasets_New\Swiggy\CSV\orders_type.csv' WITH (FORMAT csv, HEADER true);

select * from orders_type ;



create table users(
user_id	text,
name text,
Age int,
Gender text,
Marital_status	text,
Occupation text);

copy users (user_id,name,Age,Gender,Marital_status,Occupation) 
FROM 'F:\Datasets_New\Swiggy\CSV\users.csv' WITH (FORMAT csv, HEADER true);

select * from users;


                     'Basic Questions (SELECT, FROM, WHERE, GROUP BY, ORDER BY,TEXT FUNTIONS)'
				      ______________________________________________________________________
					  
'1.	What is the total number of restaurants listed in the dataset?'

   select count(r_id) from restaurant;
	
'2.	List the top 5 restaurants with the highest rating_count.'
   
   select r_name,left(rating_count,strpos(rating_count,'+')) as rating_count from restaurant
   where r_name is not null and rating_count is not null
   order by rating_count desc
   limit 5;
    
'3.	Find all restaurants located in 'India' with a rating greater than 4.5.'

    select r_id,r_name,country,rating from restaurant
	where country='India' and rating > 4.5;

'4.	How many different types of cuisine are available?'

	select distinct(cuisine) from menu;

	select count(distinct(cuisine)) from menu;
   
'5.	What is the average price of an item in the menu table?'

    select avg(price) from menu;


'6.	Count the number of users in each city and list them in descending order.'

    select R.city,count(U.user_id) as user_count from users as U inner join orders as O
	on U.user_id = O .user_id inner join restaurant as R
	on O.r_id = R.r_id
	group by R.city 
	order by user_count desc;

'7.	Find the total sales_amount for all orders placed.'

    select sum(sales_amount) from orders;

'8.	List all food items that are 'veg'.'

    select * from food
    where veg_or_non_veg ='Veg';
   
                                         
                            'Intermediate Questions (JOIN, Subqueries, Aggregate Functions)'
							 _____________________________________________________________
										
'1.	For each restaurant, calculate its total number of orders. Display the restaurant name and the order count.'

    select R.r_name,count(O.r_id) as Total_orders from restaurant as R inner join orders as O
    on R.r_id = O.r_id
    group by R.r_name;
    
'2.	Find the name of the restaurant and the item name for the most expensive item on the menu.'

'# Appraoch- 1'

    select R.r_name,F.item,M.price from restaurant as R inner join menu as M
    on R.r_id = M.r_id inner join food as F
    on M.f_id = F.f_id
    order by price desc
    limit 1;
   
'# Appraoch- 2'

    select R.r_name,F.item,M.price from restaurant as R inner join menu as M
    on R.r_id = M.r_id inner join food as F
    on M.f_id = F.f_id
    where price = (select max(price) from menu);
  
'3.	How many orders were placed by users who are married?'

   select U.user_id,U.marital_status,count(O.user_id) from users as U inner join orders as O
   on U.user_id = O.user_id
   where U.marital_status = 'Married'
   group by U.user_id,U.marital_status;
 
   select U.user_id,U.marital_status,count(O.user_id) from users as U left join orders as O
   on U.user_id = O.user_id
   where U.marital_status = 'Married'
   group by U.user_id,U.marital_status
   having count(O.user_id) <> 0;

   select U.user_id,U.marital_status,count(O.user_id) from orders as O right join  users as U
   on U.user_id = O.user_id
   where U.marital_status = 'Married'
   group by U.user_id,U.marital_status
   having count(O.user_id) <> 0;

'4.	Find the top 3 most popular food items (based on sales_qty) and their item names.'

   select F.item,sum(O.sales_qty) as total_qty from food as F inner join menu as M
   on F.f_id = M.f_id inner join orders as O
   on M.r_id = O.r_id
   group by F.item
   order by total_qty desc
   limit 3;

   
'5.	Calculate the average sales_amount per user. List the user name and their average spending.'

    select U.name,avg(O.sales_amount) from users as U inner join  orders as O
	on U.user_id = O.user_id
	group by U.name;

    select U.name,avg(O.sales_amount) from users as U left join  orders as O
	on U.user_id = O.user_id
	group by U.name
	having avg(O.sales_amount) is not null;


	select U.name,avg(O.sales_amount) from orders as O right join users as U 
	on U.user_id = O.user_id
	group by U.name 
	having avg(O.sales_amount) is not null;

'6.	Identify the restaurants that have both 'veg' and 'non-veg' items on their menu.'

    select R.r_name from restaurant as R inner join menu as M
    on R.r_id = M.r_id inner join food as F
    on M.f_id = F.f_id
	group by R.r_name 
	having
    count(case when F.veg_or_non_veg = 'veg' then 1 end) > 0
    and
    count(case when F.veg_or_non_veg = 'non-veg' then 1 end) > 0;

'7.	Find the total number of orders for each cuisine type.'

	select M.cuisine,count(O.r_id) as total_orders from menu as M inner join orders as O
	on M.r_id = O.r_id
	group by M.cuisine
	order by total_orders desc;

	select M.cuisine,count(O.r_id) from menu as M left join orders as O
	on M.r_id = O.r_id
	group by M.cuisine
	having count(O.r_id) <> 0
    order by count(O.r_id) desc;

	select M.cuisine,count(O.r_id) from orders as O right join menu as M
	on M.r_id = O.r_id
	group by M.cuisine
	having count(O.r_id) <> 0
    order by count(O.r_id) desc;

'8.	List all users who have not placed any orders.'

    select	U.user_id,U.name,count(O.user_id) from users as U left join orders as O
    on U.user_id = O.user_id
    group by U.user_id,U.name
    having count(O.user_id)= 0;

                          'Advanced Questions (Window Functions, CTEs, Complex Joins)'
						   _________________________________________________________
						   
'1.	Calculate the moving average of sales_amount over a 7-day period. This helps identify sales trends.'
    select order_date,sum(sales_amount),
    avg(sum(sales_amount)) over 
                  (order by order_date rows between 6 preceding and current row) as moving_avg_7Days
				  from orders
				  group by order_date
				  order by order_date;


'2.	Find the top 5 customers who have spent the most money, but only include customers who have placed'
'at least 10 orders. Use a CTE to make the query readable.'


    with my_cte1 as (select U.user_id,count(O.user_id),sum(O.sales_amount) as total_spending from users as U inner join orders as O
    on U.user_id = O.user_id
	group by U.user_id
	having count(O.user_id) >= 10
	order by total_spending desc
	limit 5)
 
   select * from my_cte1;
   


    with my_cte2 as (select U.user_id,count(O.user_id) as total_orders,sum(O.sales_amount) as total_spending from users as U inner join orders as O
    on U.user_id = O.user_id
	group by U.user_id
	order by total_spending desc)

	select * from my_cte2
	where total_orders >=10
	limit 5;

'3.	For each restaurant, rank its food items by price from most expensive to least.'

   select R.r_id,F.item,M.price, 
   rank() over (partition by R.r_id order by M.price desc) as item_rank 
   from restaurant as R inner join menu as M 
   on R.r_id = M.r_id inner join food as F
   on M.f_id = F.f_id;
   
                     
   select R.r_id,F.item,M.price,
   rank() over (partition by R.r_id order by M.price desc) as item_rank,
   dense_rank() over (partition by R.r_id order by M.price desc) as item_dense_rank,
   row_number() over (partition by R.r_id order by M.price desc) as item_row_num 
   from restaurant as R inner join menu as M 
   on R.r_id = M.r_id inner join food as F
   on M.f_id = F.f_id;


'4.	Find the user_ids of customers whose sales_amount on a single order was'
'higher than the average sales_amount of all orders for the same restaurant.'

    select user_id,sales_amount
      from(select r_id,user_id,sales_amount,avg(sales_amount) over(partition by r_id) as avg_amount
	  from orders)
	  where sales_amount >avg_amount;
	  

'5.	Identify the restaurant that had the highest total sales_amount on a single day.'

   select order_date,r_id,total_sales from
   (select order_date,r_id,sum(sales_amount) as total_sales ,
       rank() over (partition by order_date order by sum(sales_amount) desc ) as daily_total_amount
	   from orders
	   group by order_date,r_id
	   )
	   where daily_total_Amount =1;
      

'6.	Using a subquery, find the name of all restaurants that have at least one food item with a price lower than' 
'the overall average menu price.'

   select distinct(R.r_name) from restaurant as R inner join menu as M
   on R.r_id = M.r_id
   where M.price < (select avg(price) from menu);

 
'7.	Find the user_id of the user who has ordered from the highest number of different restaurants.'

   select user_id,count(distinct(r_id)) as total_orders,
	dense_rank() over (order by count(distinct(r_id)) desc) as rank 
	from orders
    group by user_id 
    limit 1;
	
   select user_id,count(distinct(r_id)) as total_orders from orders
   group by user_id 
   order by total_orders desc
   limit 1;
  

   select U.user_id,count(distinct(O.r_id)) as total_orders from users as U inner join orders as O
   on U.user_id = O.user_id
   group by U.user_id 
   order by total_orders desc
   limit 1;
  

   select U.user_id,count(distinct(O.r_id)) as total_orders from users as U left join orders as O
   on U.user_id = O.user_id
   group by U.user_id 
   order by total_orders desc
   limit 1;

'8.	Determine the most popular cuisine based on the total sales_qty of items from that cuisine.'
   
select R.cuisine,sum(O.sales_qty) as total_quantity,
	   dense_rank() over (order by sum(O.sales_qty) desc) as rank 
	   from restaurant as R inner join orders as O
	   on R.r_id = O.r_id
	   group by R.cuisine
	   limit 1;