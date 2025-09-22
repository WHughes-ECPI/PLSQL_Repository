--Question 1:
alter table orders
    add constraint fk_orders_user
    foreign key (userid)
    references userbase (userid);
alter table orders
    add constraint fk_orders_product
    foreign key (productcode)
    references productlist (productcode);
alter table reviews
    add constraint fk_reviews_user
    foreign key (userid)
    references userbase (userid);
alter table reviews
    add constraint fk_reviews_product
    foreign key (productcode)
    references productlist (productcode);
alter table userlibrary
    add constraint fk_ul_user
    foreign key (userid)
    references userbase (userid);
alter table userlibrary
    add constraint fk_ul_product
    foreign key (productcode)
    references productlist (productcode);
--Question 2:
select firstname || ' ' || lastname as full_name, username
from userbase
where (months_between(trunc(sysdate), birthday) / 12) >= 18;
--Question 3:
select max(length(username)) as max_username_length, round(avg(length(username)), 2) as avg_username_length
from userbase;
--Question 4:
select question
from securityquestion
where question like 'What is%' or question like 'What was%';
--Question 5:
select productcode, min(rating) as lowest_rating, count(*) as review_count
from reviews
group by productcode
order by review_count desc, productcode;
--Question 6:
select productcode, count(distinct userid) as users_at_position1
from wishlist
where position = 1
group by productcode
order by users_at_position1 desc, productcode;
--Question 7:
select userid, round(sum(price), 2) as total_spent
from orders
group by userid;
--Question 8:
select purchasedate, round(sum(price), 2) as profit
from orders
group by purchasedate
order by profit desc, purchasedate desc;
--Question 9:
select productcode, sum(hoursplayed) as total_hours
from userlibrary
group by productcode
order by total_hours desc, productcode
fetch first 5 rows only;
--Question 10:
create or replace view view_infraction_count as 
select userid, count(*) as infraction_count
from infractions
group by userid;
--Question 11:
create or replace view view_user_offense as
select userid, rulenum, count(*) as times_broken
from infractions
group by userid, rulenum;
--Question 12:
select rulenum, penalty, count(*) as times_assigned
from infractions
group by rulenum, penalty
order by rulenum, times_assigned desc, penalty;
--Question 13:
select
round(avg(dateupdated - datesubmitted), 4) as avg_days,
round(max(dateupdated - datesubmitted), 4) as max_days,
round(min(dateupdated - datesubmitted), 4) as min_days,
round(avg(dateupdated - datesubmitted)*24, 2) as avg_hours,
round(max(dateupdated - datesubmitted)*24, 2) as max_hours,
round(min(dateupdated - datesubmitted)*24, 2) as min_hours
from usersupport
where status = 'Closed';
--Question 14:
select email, issue, count(*) as submit_count
from usersupport
where status = 'New'
group by email, issue, datesubmitted
order by submit_count desc, datesubmitted desc, email, issue;
--Question 15:
select userid, firstname, lastname, password
from userbase
where instr(lower(password), lower(firstname)) > 0
   or instr(lower(password), lower(lastname)) > 0
order by userid;
--Question 16:
select publisher, round(avg(price), 2) as avg_price
from productlist
group by publisher
order by publisher;
--Question 17:
create or replace view view_old_products as
select productname, price as original_price, round(price * 0.75, 2) as discounted_price, releasedate
from productlist
where releasedate <= add_months(trunc(sysdate), -60);
--Question 18:
select genre, max(price) as max_price, min(price) as min_price
from productlist
group by genre
order by genre;
--Question 19:
create or replace view view_chatlog_last_week as 
select *
from chatlog
where datesent between (trunc(sysdate) - 7) and sysdate;
--Question 20:
create or replace view view_recent_penalties as
select userid, dateassigned, penalty
from infractions
where penalty is not null
    and dateassigned >= (sysdate - 30);