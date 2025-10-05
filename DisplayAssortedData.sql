--Question 1:
select userid
from userbase
minus
select userid
from orders;
--Question 2:
select productcode 
from productlist
minus
select productcode
from reviews;
--Question 3:
select u.*,
    case
        when trunc(months_between(sysdate, u.birthday)/ 12) >= 18 then 'Adult'
        else 'Minor'
      end as age_flag
from userbase u;
--Question 4:
select p.*,
    case
        when p.price <= 20 then 'On Sale'
        else 'Base Price'
       end as price_flag
from productlist p;
--Question 5:
select distinct l.userid
from userlibrary l
where l.productcode = 'Game6'
    and exists (
        select 1
        from userprofile p
        where p.userid = l.userid
            and p.imagefile is not null
    );
--Question 6:
select productcode 
from wishlist 
where position in (1,2)
intersect
select productcode
from reviews
where rating >=3;
--Question 7:
select u1.username as username_A, u2.username as username_B, u1.birthday
from userbase u1
join userbase u2
    on u1.birthday = u2.birthday
    and u1.userid < u2.userid;
--Question 8:
select *
from userlibrary
cross join wishlist;
--Question 9:
select 'user' as rec_type, to_char(u.userid) as key1, u.username as name_or_title, u.email as extra_info
from userbase u
union all
select 'product' as rec_type, p.productcode as key1, p.productname as name_or_title, to_char(p.price) as extra_info
from productlist p;
--Question 10:
select 'chat' as activity_type, cl.senderid, cl.content as user_activity
from chatlog cl
union all
select 'profile' as activity_type, p.userid, p.description as user_activity
from userprofile p;
--Question 11:
select username
from userbase
where userid in (
    select userid from userbase
    minus
    select userid from infractions
);
--Question 12:
select distinct u.username, u.email
from userbase u
join infractions i
on i.userid = u.userid
where i.penalty is not null;
--Question 13:
select distinct u.username, u.email
from userbase u
join infractions i
on i.userid = u.userid
where i.penalty is not null;
--Question 14:
select trunc(dateassigned) as date_entered
from infractions
intersect
select trunc(datesubmitted) as date_entered
from usersupport;
--Question 15:
select cr.title, i.penalty
from communityrules cr
join infractions i
on i.rulenum = cr.rulenum;
--Question 16:
select cr.*,
    case
        when cr.severitypoint >= 10 then 'Bannable'
        else 'Appealable'
    end as Enforcement_flag
from communityrules cr;
--Question 17:
select s.*,
    case
        when upper(s.status) <> 'CLOSED'
            and (s.dateupdated is null or s.dateupdated < sysdate - 7)
          then 'High Priority'
        else 'Normal'
    end as priority_flag
from usersupport s;
--Question 18:
select *
from usersupport
cross join infractions;
--Question 19:
select sa.ticketid as ticket_a, sb.ticketid as ticket_b, trunc(sa.dateupdated) as same_day
from usersupport sa
join usersupport sb
    on trunc(sa.dateupdated) = trunc(sb.dateupdated)
    and sa.ticketid < sb.ticketid
where upper(sa.status) = 'CLOSED'
    and upper(sb.status) = 'CLOSED';
--Question 20:
select 'user' as rec_type, u.userid, u.username as who, null as what, null as when_ts
from userbase u
union all
select 'infraction' as rec_type,
    i.userid,
    (select username from userbase where userid = i.userid) as who,
    i.penalty as what,
    i.dateassigned as when_ts
from infractions i;