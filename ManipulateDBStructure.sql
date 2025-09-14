--Question 1:
alter table productlist add (price  number(8,2));
alter table productlist add (description varchar(250));
merge into productlist p
using (
    select s.productcode, s.price, s.description
    from storefront s
) src
on (p.productcode = src.productcode)
when matched then
    update set p.price = src.price, p.description = src.description;
drop table storefront purge;

--Question 2:
create table CHATLOG (
    CHATID      number(3)       not null,
    RECEIVERID  number(3)       not null,
    SENDERID    number(3)       not null,
    DATESENT    date            not null,
    CONTENT     varchar(250)    not null,
    constraint PK_CHATLOG primary key (CHATID),
    constraint FK_CHATLOG_RECEIVER foreign key (RECEIVERID)
        references userbase (userid),
    constraint FK_CHATLOG_SENDER foreign key (SENDERID)
        references userbase (userid)
);
insert into CHATLOG (CHATID, RECEIVERID, SENDERID, DATESENT, CONTENT)
select
    rn as CHATID,
    rcv.USERID as RECEIVERID,
    snd.USERID as SENDERID,
    trunc(sysdate) - mod(rn, 10) + (rn/1000) as DATESENT,
    'Sample message #' || rn || ' from ' || snd.USERID || ' to ' || rcv.USERID
from (
    select u1.USERID, u2.USERID as SENDERID_PAIR,
        row_number() over (order by u1.USERID, u2.USERID) rn
    from userbase u1
    join userbase u2 on u2.USERID <> u1.USERID
) pairs
join userbase rcv on rcv.USERID = pairs.USERID
join userbase snd on snd.USERID = pairs.SENDERID_PAIR
where rn <= 12;

--Question 3:
create table friendslist (
    userID  number(3)   not null,
    friendID number(3)  not null,
    constraint PK_FRIENDSLIST primary key (userID, friendID),
    constraint FK_FRIENDSLIST foreign key (userID)
        references userbase (userID),
    constraint FK_FRIENDSLIST_FRIEND foreign key (friendID)
        references userbase (userID),
    constraint CK_FRIENDSLIST_NOSELF check (userID <> friendID)
);
insert into friendslist (userID, friendID)
select u1.userID, u2.userID
from (
    select u1.userID, u2.userID as friendID,
        ROW_NUMBER() over (order by u1.userID, u2.userID) rn
    from userbase u1
    join userbase u2 on u2.userID <> u1.userID
) x
join userbase u1 on u1.userID = x.userID
join userbase u2 on u2.userID = x.friendID
where x.rn <= 12;

--Question 4:
create table wishlist (
    userID      number(3)       not null,
    productcode varchar(250)    not null,
    position    number(3)       not null,
    constraint PK_wishlist primary key (userID, productcode),
    constraint FK_wishlist foreign key (userID)
        references userbase (userID),
    constraint FK_wishlist_product foreign key (productcode)
        references productlist (productcode)
);
insert into wishlist (userID, productcode, position)
with u as (
    select userID from userbase fetch first 6 rows only
),
p as (
    select productcode from productlist fetch first 6 rows only
),
pairs as (
    select u.userID, p.productcode,
            row_number() over (partition by u.userID order by p.productcode) as pos,
            row_number() over (order by u.userID, p.productcode) as rn
    from u cross join p
)
select userID, productcode, pos
from pairs
where rn <= 12;

--Question 5:
create table userprofile (
    userID      number(3)       not null,
    imagefile   varchar(250)    not null,
    description varchar(250),
    constraint PK_userprofile primary key (userID),
    constraint FK_userprofile foreign key (userID)
        references userbase (userID)
);
insert into userprofile (userID, imagefile, description)
select
    u.userID,
    u.userID || '.png',
    'image from ' || u.userID
from (
    select userID, row_number() over (order by userID) rn
    from userbase
) u
where u.rn <= 10;

--Question 6:
create table securityquestion (
    questionID      number(3)       not null,
    userID          number(3)       not null,
    question        varchar(250)    not null,
    answer          varchar(250)    not null,
    constraint PK_securityquestion primary key (questionID),
    constraint FK_securityquestion foreign key (userID)
        references userbase (userID)
);
insert into securityquestion (questionID, userID, question, answer)
with base as (
    select userID, row_number() over    (order by userID) rn
    from userbase
    fetch first 12 rows only
),
q as (
    select 1 as qn, 'What was your pet''s first name?'      as qtxt, 'Simba' as atxt from dual union all
    select 2,       'What state were you born in?'          , 'Oklahoma' from dual union all
    select 3,       'What is your favorite color?'          , 'Yellow' from dual union all
    select 4,       'What is your childhood friend''s name?', 'Ben' from dual union all
    select 5,       'What was your first car?'              , 'Lancer' from dual union all
    select 6,       'Name of your first crush?'             , 'Heather' from dual union all
    select 7,       'What is your favorite holiday?'        , 'Christmas' from dual union all
    select 8,       'What is your favorite food?'           , 'Alfredo' from dual union all
    select 9,       'What is your favorite sport?'          , 'Hockey' from dual union all
    select 10,       'What is your favorite book?'           , 'Halo' from dual union all
    select 11,       'What is your favorite drink?'          , 'RedBull' from dual union all
    select 12,      'Where was your first house located?'   , 'Newport News' from dual
)
select
    1000 + rn as questionID,
    b.userID,
    q.qtxt as question,
    q.atxt as answer
from base b
join q on MOD(b.rn-1, 12) + 1 = q.qn;

--Question 7:
create table communityrules (
    rulenum         number(3)       not null,
    title           varchar(250)    not null,
    description     varchar(250)    not null,
    severitypoint   number(4)       not null,
    constraint PK_COMMUNITYRULES primary key (rulenum)
);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (101, 'Respectful Conduct', 'No harassment, hate speech, or targeted abuse.', 100);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (102, 'No Spam', 'Avoid repetitive or promotional spam in chats or posts.', 60);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (103, 'Keep it safe for work', 'No NSFW content or links', 80);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (104, 'No Doxxing', 'Never share private or indentifying information', 120);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (105, 'Report Exploits', 'Do not share or use cheats/hacks; report exploits responsibly.', 90);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (106, 'Constructive Feedback', 'Critique ideas, not people. Stay constructive.', 40);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (107, 'Appropriate Usernames', 'Usernames must be appropriate and non-inflammatory.', 30);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (108, 'English in Public Channels', 'Use English in public/global channels for moderation clarity.', 20);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (109, 'No Impersonation', 'Do not impersonate staff or other users.', 110);
insert into COMMUNITYRULES (rulenum, title, description, severitypoint) values (110, 'Age-Appropriate Links', 'No links to age-restricted or illegal content.', 95);

--Question 8:
create table infractions (
    infractionID         number          not null,
    userID              number(3)       not null,
    rulenum             number(3)       not null,
    dateassigned        date            not null,
    penalty             varchar(250)    not null,
    constraint PK_INFRACTIONS primary key (infractionID),
    constraint FK_INFRACTIONS foreign key (userID)
        references userbase (userID),
    constraint FK_INFRACTIONS_RULE foreign key (rulenum)
        references communityrules (rulenum)
);
insert into infractions (infractionID, userID, rulenum, dateassigned, penalty)
with u as (
    select userID, row_number() over (order by userID) rn
    from userbase
    fetch first 12 rows only
),
r as (
    select rulenum, row_number() over (order by rulenum) rr
    from communityrules
),
pairs as (
    select u.userID, r.rulenum,
            row_number() over (order by u.rn, r.rr) as rn
    from u
    join r on MOD(u.rn-1, (select count(*) from r)) + 1 = r.rr
)
select 2000 + rn as infractionID, userID, rulenum,
    trunc(sysdate) - MOD(rn, 14) as dateassigned,
    case when MOD(rn, 3) = 0 then '24h chat mute'
         when MOD(rn, 3) = 1 then 'Warning notice'
         else '7-day suspension' end as penalty
from pairs
where rn <= 12;

--Question 9:
create table usersupport (
    ticketid        number          not null,
    email           varchar(250)    not null,
    issue           varchar(250)    not null,
    datesubmitted   date            not null,
    dateupdated     date            not null,
    status          varchar(250)    not null,
    constraint PK_USERSUPPORT primary key (ticketid)
);
insert into usersupport (ticketid, email, issue, datesubmitted, dateupdated, status)
select
    3000 + rn as ticketid,
    'User' || rn || '@vaporgames.com' as email,
    case when MOD(rn, 4) = 1 then 'Unable to login'
         when MOD(rn, 4) = 2 then 'Purchase not showing in library'
         when MOD(rn, 4) = 3 then 'Report player misconduct'
         else 'Refund request' end as issue,
    trunc(sysdate) - (7 + MOD(rn, 7)) as datesubmitted,
    trunc(sysdate) - MOD(rn, 7)       as dateupdated,
    case when MOD(rn, 3) = 0 then 'Closed'
         when MOD(rn, 3) = 1 then 'Open'
         else 'In Progress' end as status
from (
    select level rn from dual connect by level <= 12
);

--Question 10:
create or replace view VW_UNIQUE_SECURITYQUESTIONS as
select distinct question
from securityquestion;
create or replace view VW_ACTIVE_TICKETS as 
select ticketid, email, issue, dateupdated
from usersupport
where status in ('Open','In Progress')
order by dateupdated;