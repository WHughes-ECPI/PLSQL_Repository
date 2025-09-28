--Question 1:
select u.username, min(r.rating) as lowest_rating
from userbase u
left join reviews r on r.userid = u.userid
group by u.username
order by u.username;
--Question 2:
select u.username, u.email, s.question, s.answer
from userbase u
left join securityquestion s on s.userid = u.userid;
--Question 3:
select u.firstname, u.email, u.walletfunds
from userbase u
where not exists (
    select 1 from wishlist w where w.userid = u.userid
)
order by u.firstname, u.email;
--Question 4:
select u.username, nvl(count(o.orderid), 0) as num_products_ordered
from userbase u
left join orders o on o.userid = u.userid
group by u.username
order by u.username;
--Question 5:
select distinct u.username, floor(months_between(trunc(sysdate), u.birthday) / 12) as age_years
from userbase u
join orders o on o.userid = u.userid
where o.purchasedate >= add_months(trunc(sysdate), -6)
order by u.username;
--Question 6:
with friend_counts as (
    select f.userid, count(distinct f.friendid) as friend_count
    from friendslist f
    group by f.userid
),
max_count as (
    select max(friend_count) as max_friend_count from friend_counts
)
select u.username, u.birthday
from userbase u
join friend_counts f on f.userid = u.userid
join max_count m on m.max_friend_count = f.friend_count;
--Question 7:
select distinct p.productname, p.releasedate, p.price, p.description
from productlist p
join wishlist w on w.productcode = p.productcode;
--Question 8:
select p.productname, max(r.rating) as highest_rating, count(r.review) as review_count
from reviews r
join productlist p on p.productcode = r.productcode
group by p.productname
order by highest_rating desc, p.productname;
--Question 9:
create or replace view view_product_rating_1_5 as
select p.productname, p.genre, r.rating
from productlist p
join reviews r on r.productcode = p.productcode
where r.rating in (1, 5)
order by r.rating asc;
--Question 10:
select p.genre, count(*) as products_ordered
from orders o
join productlist p on p.productcode = o.productcode
group by p.genre
order by p.genre;
--Question 11:
create or replace view view_publisher_price_hours as 
select p.publisher, avg(p.price) as avg_price, nvl(sum(u.hoursplayed), 0) as sum_hoursplayed
from productlist p
left join userlibrary u on u.productcode = p.productcode
group by p.publisher;
--Question 12:
select p.publisher, sum(o.price) as total_spent
from orders o
join productlist p on p.productcode = o.productcode
group by p.publisher
order by total_spent desc, p.publisher;
--Question 13:
select s.ticketid, u.username, s.email, s.issue, s.status, s.dateupdated
from usersupport s
left join userbase u on u.email = s.email
where s.status in ('New', 'In Progress')
order by s.dateupdated desc, s.ticketid;
--Question 14:
select u.username, count(s.ticketid) as num_tickets
from userbase u
left join usersupport s on s.email = u.email
group by u.username;
--Question 15:
select distinct u.userid, s.email
from usersupport s
join userbase u on u.email = s.email
where lower(s.email) like '%' || lower(u.firstname) || '%'
   or lower(s.email) like '%' || lower(u.lastname) || '%'
   or lower(s.email) like '%' || lower(u.firstname || u.lastname) || '%'
   or lower(s.email) like '%' || lower(u.lastname || u.firstname) || '%'
order by u.userid, s.email;
--Question 16:
select distinct s.email
from usersupport s
where s.status in  ('New', 'In Progress')
    and not exists (
        select 1 from userbase u where lower(u.email) = lower(s.email)
    )
order by s.email;
--Question 17:
select distinct s.ticketid, u.firstname, u.lastname, u.username
from usersupport s
join userbase u
    on lower(s.issue) like '%' || lower(u.username) || '%'
order by s.ticketid, u.username;
--Question 18:
select distinct u.username, u.password
from usersupport s
join userbase u on lower(u.email) = lower(s.email)
order by u.username;
--Question 19:
create or replace view view_recent_penalties as
select u.username, i.dateassigned, i.penalty
from infractions i
join userbase u on u.userid = i.userid
where i.penalty is not null
    and i.dateassigned >= add_months(trunc(sysdate), -1);
--Question 20:
select u.username, u.email
from userbase u
where floor(months_between(trunc(sysdate), u.birthday) / 12) >= 18
    and not exists (
        select 1
        from infractions i
        where i.userid = u.userid
            and i.dateassigned >= add_months(trunc(sysdate), -4)
    )
order by u.username;
--Question 21:
select u.username, i.dateassigned, (to_char(i.rulenum) || ' ' || r.title) as full_guideline
from infractions i
join userbase u on u.userid = i.userid
join communityrules r on r.rulenum = i.rulenum
order by u.username, i.dateassigned;
--Question 22:
select u.userid, u.username, u.email, nvl(sum(r.severitypoint), 0) as total_severitypoints
from userbase u
left join infractions i on i.userid = u.userid
left join communityrules r on r.rulenum = i.rulenum
group by u.userid, u.username, u.email
order by total_severitypoints desc, u.userid;
--Question 23:
select r.title, r.description, i.penalty
from communityrules r
join infractions i on i.rulenum = r.rulenum
order by r.title, i.penalty;
--Question 24:
select u.username, count(*) as infraction_count
from userbase u
join infractions i on i.userid = u.userid
group by u.username
having count(i.userid) >= 15
order by infraction_count desc, u.username;