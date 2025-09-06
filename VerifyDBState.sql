--Question 1
select user_id, username, created, password_change_date from user_users;
--Question 2
select * from user_tables;
--Question 3
desc orders;
desc productlist;
desc reviews;
desc storefront;
desc userbase;
desc userlibrary;
--Question 4
select * from orders;
select * from productlist;
select * from reviews;
select * from storefront;
select * from userbase;
select * from userlibrary;
--Question 5
select table_name, constraint_name, constraint_type, status from user_constraints;
--Question 6
select view_name, text from user_views;
--Question 7
select username from userbase order by username asc;
--Question 8
select firstname, lastname, username, password, email from userbase where lower(email) like '%yahoo.%';
--Question 9
select username, birthday, walletfunds from userbase where walletfunds < 25;
--Question 10
select userid, productcode from userlibrary where hoursplayed > 100;
--Question 11
select distinct productcode from userlibrary where hoursplayed < 10;
--Question 12
select distinct publisher from productlist where publisher is not null;
--Question 13
select productname, releasedate, publisher, genre from productlist order by genre, productname;
--Question 14
select productcode, publisher from productlist where upper(genre) = 'STRATEGY';
--Question 15
select productcode, description, price from storefront where price > 25 order by price desc;
--Question 16
select inventoryid, price from storefront order by price asc;
--Question 17
select productcode, review from reviews where rating = 1;
--Question 18
select productcode, review from reviews where rating >= 4;
--Question 19
select distinct userid from orders where userid is not null;
--Question 20
select * from orders order by purchasedate asc;