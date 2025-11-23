
-- Создание отдельной базы данных для ДЗ2
create database home_work_2


-- Таблица покупателей
create table if not exists customer(
	customer_id				serial primary key,
	first_name				varchar(150),
	last_name				varchar(150),
	gender					varchar(10),
	DOB						date,
	job_title				varchar(150),
	job_industry_category	varchar(50),
	wealth_segment			varchar(50),
	deceased_indicator		varchar(1),
	owns_car				varchar(3),
	address					varchar(50),
	postcode				varchar(4),
	state					varchar(50),
	country					varchar(50),
	property_valuation		int
)

copy customer from 'D:\mipt\data_bases\hw2\customer.csv' delimiter ';' csv header

select count(*) from customer


-- Таблица товаров
create table if not exists product(
	product_id		int,
	brand			varchar(50),
	product_line	varchar(50),
	product_class	varchar(50),
	product_size	varchar(20),
	list_price		decimal(15, 2),
	standard_cost	decimal(15, 2)
)

copy product from 'D:\mipt\data_bases\hw2\product.csv' delimiter ',' csv header

select count(*) from product


-- Таблица заказов
create table if not exists orders(
	order_id 		serial primary key,
	customer_id 	int references customer (customer_id),
	order_date		date,
	online_order	bool,
	order_status	varchar(20)
)

copy orders from 'D:\mipt\data_bases\hw2\orders_new.csv' delimiter ',' csv header

select count(*) from orders


-- Таблица товаров заказов
create table order_items(
	order_item_id				serial primary key,
	order_id					int,
	product_id					int,
	quantity					decimal(7, 2),
	item_list_price_at_sale		decimal(15, 2),
	item_standard_cost_at_sale	decimal(15, 2)
)

copy order_items from 'D:\mipt\data_bases\hw2\order_items.csv' delimiter ',' csv header

select count(*) from order_items


-- 1. Вывести все уникальные бренды, у которых есть хотя бы один продукт со стандартной стоимостью выше 1500 долларов, и суммарными продажами не менее 1000 единиц.
-- Из таблицы product выбираем brand, фильтруем по standard_cost > 1500. Из таблицы product_id выбираем product_id товаров, которые имеют продажи не меньше тысячи
-- Фильтруем первый запрос по результатам второго
select distinct
	brand
from
	product 
where
	standard_cost > 1500
	and product_id in (
		select
			oi.product_id
		from
			order_items as oi
		group by
			oi.product_id
		having SUM(quantity) >= 1000
	)


-- 2. Для каждого дня в диапазоне с 2017-04-01 по 2017-04-09 включительно вывести количество подтвержденных онлайн-заказов и количество уникальных клиентов, совершивших эти заказы.
	
	select
		order_date,
		count(*) as approved_online_count,
		count(distinct customer_id) as unique_customers_count
	from
		orders
	where
		order_date between '2017-04-01' and '2017-04-09'
		and order_status = 'Approved'
		and online_order
	group by
		order_date
	--having
	--		count(*) != count(distinct customer_id)
		

	
-- 3. Вывести профессии клиентов:
--		a) из сферы IT, чья профессия начинается с Senior;
--		b) из сферы Financial Services, чья профессия начинается с Lead.
--	Для обеих групп учитывать только клиентов старше 35 лет. Объединить выборки с помощью UNION ALL.
		
		
select distinct
	job_title
--	(Current_Date - DOB) / 365.25 as age,
--	age(Current_Date, DOB) as age_2,
--	extract(YEAR from age(Current_Date, DOB)) as years
from
	customer
where
	extract(YEAR from age(Current_Date, DOB)) > 35
	and job_industry_category = 'IT'
	and (job_title like 'Senior%' 
		or job_title like 'senior%')	
union all
select distinct
	job_title
from
	customer
where
	extract(YEAR from age(Current_Date, DOB)) > 35
	and	job_industry_category = 'Financial Services'
	and (job_title like 'Lead%' 
		or job_title like 'lead%')
		
		
		
-- 4. Вывести бренды, которые были куплены клиентами из сферы Financial Services, но не были куплены клиентами из сферы IT.

select distinct
--	items.product_id,
--	items.order_id,
--	orders.customer_id,
--	customer.first_name,
--	customer.job_industry_category,
	product.brand
from
	order_items as items
join orders
	on items.order_id = orders.order_id
join customer
	on orders.customer_id = customer.customer_id
join product
	on items.product_id = product.product_id
where
	job_industry_category = 'Financial Services'
	and brand not in (
		select distinct
			product.brand
		from
			order_items as items
		join orders
			on items.order_id = orders.order_id
		join customer
			on orders.customer_id = customer.customer_id
		join product
			on items.product_id = product.product_id
		where
			job_industry_category = 'IT'
	)


	
-- Trek Bicycles
-- WeareA2B
-- Solex
-- Giant Bicycles
-- OHM Cycles
-- Norco Bicycles	
	
	
select distinct
	product.brand
from
	order_items as items
join orders
	on items.order_id = orders.order_id
join customer
	on orders.customer_id = customer.customer_id
join product
	on items.product_id = product.product_id
where
	job_industry_category = 'IT'
	

-- WeareA2B
-- Trek Bicycles
-- Solex
-- Giant Bicycles
-- OHM Cycles
-- Norco Bicycles
	
	
	
-- 5. Вывести 10 клиентов (ID, имя, фамилия), которые совершили наибольшее количество онлайн-заказов (в штуках) брендов Giant Bicycles, Norco Bicycles, Trek Bicycles,
-- при условии, что они активны и имеют оценку имущества (property_valuation) выше среднего среди клиентов из того же штата.

	
select
    customer.customer_id,
    customer.first_name,
    customer.last_name,
    count(distinct orders.order_id) as order_count
from 
	customer
join orders 
    on customer.customer_id = orders.customer_id
join order_items as items 
    on orders.order_id = items.order_id
join product 
    on items.product_id = product.product_id
where
	orders.online_order
    and (orders.order_status = 'Approved' or orders.order_status = 'approved')
    and customer.deceased_indicator = 'N'
    and product.brand in ('Giant Bicycles', 'Norco Bicycles', 'Trek Bicycles')
    and customer.property_valuation > (
        select
        	avg(customer.property_valuation) 
        from
        	customer 
        where
        	customer.state = customer.state
    )
group by
	customer.customer_id, customer.first_name, customer.last_name
order by
	order_count desc
limit 10


select
	state,
	avg(customer.property_valuation)
from
    customer
group by
	state


-- 6. Вывести всех клиентов (ID, имя, фамилия), у которых нет подтвержденных онлайн-заказов за последний год, но при этом они владеют автомобилем и их сегмент благосостояния не Mass Customer 
select
    customer.customer_id,
    customer.first_name,
    customer.last_name
--    customer.owns_car,
--	customer.wealth_segment
from 
    customer
where 
    customer.owns_car = 'Yes'
    and customer.wealth_segment != 'Mass Customer'
    and customer.deceased_indicator = 'N'
    and customer.customer_id not in (
        select distinct
        	orders.customer_id
        from
        	orders
        where
        	orders.order_status = 'Approved'
            and orders.online_order = true
            and extract(year from age(current_date, orders.order_date)) < 1
    )
order by 
    customer.customer_id
    
    
-- 7. Вывести всех клиентов из сферы 'IT' (ID, имя, фамилия), которые купили 2 из 5 продуктов с самой высокой list_price в продуктовой линейке Road
select
    customer.customer_id,
    customer.first_name,
    customer.last_name
from 
    customer
join orders 
    on customer.customer_id = orders.customer_id
join order_items 
    on orders.order_id = order_items.order_id
join product 
    on order_items.product_id = product.product_id
where 
    customer.job_industry_category = 'IT'
    and product.product_id in (
        select
            product_id
        from 
            product
        where 
            product_line = 'Road'
        order by 
            list_price desc
        limit 5
    )
group by 
    customer.customer_id, customer.first_name, customer.last_name
having 
    count(distinct product.product_id) >= 2
    
    

select
	product_id,
	list_price
from 
	product
where 
	product_line = 'Road'
order by 
	list_price desc
--limit 5
  
	
-- 8. Вывести клиентов (ID, имя, фамилия, сфера деятельности) из сфер IT или Health, которые совершили не менее 3 подтвержденных заказов в период 2017-01-01 по 2017-03-01,
--	и при этом их общий доход от этих заказов превышает 10 000 долларов.
--	Разделить вывод на две группы (IT и Health) с помощью UNION.
	
select
    customer.customer_id,
    customer.first_name,
    customer.last_name,
    customer.job_industry_category
 --   count(distinct orders.order_id) as order_count
 --   sum(order_items.quantity * order_items.item_list_price_at_sale) as sum
from 
    customer
join orders 
    on customer.customer_id = orders.customer_id
join order_items 
    on orders.order_id = order_items.order_id
where 
    customer.job_industry_category = 'IT'
    and (orders.order_status = 'Approved' or orders.order_status = 'approved')
    and orders.order_date between '2017-01-01' and '2017-03-01'
group by 
    customer.customer_id, customer.first_name, customer.last_name, customer.job_industry_category
having 
    count(distinct orders.order_id) >= 3
    and sum(order_items.quantity * order_items.item_list_price_at_sale) > 10000
union
select
    customer.customer_id,
    customer.first_name,
    customer.last_name,
    customer.job_industry_category
--    count(distinct orders.order_id),
--   	sum(order_items.quantity * order_items.item_list_price_at_sale)
from 
    customer
join orders 
    on customer.customer_id = orders.customer_id
join order_items 
    on orders.order_id = order_items.order_id
where 
    customer.job_industry_category = 'Health'
    and (orders.order_status = 'Approved' or orders.order_status = 'approved')
    and orders.order_date between '2017-01-01' and '2017-03-01'
group by 
    customer.customer_id, customer.first_name, customer.last_name, customer.job_industry_category
having 
    count(distinct orders.order_id) >= 3
    and sum(order_items.quantity * order_items.item_list_price_at_sale) > 10000
    
    
