use Social_Media;

-- First explore the tables 
show tables;
-- explore users table
select * from users;
select count(*) from users;

-- explore posts table
select * from posts;
select count(*) from posts;

-- explore comments table
select * from comments;
select count(*) from comments;

-- explore likes table
select * from likes;
select count(*) from likes;

-- explore followers table
select * from followers;
select count(*) from followers;

-- explore hashtags table
select * from hashtags;
select count(*) from hashtags;

-- explore post_hashtags table
select * from post_hashtags;
select count(*) from post_hashtags;

-- Q1
-- find top 10 active users combining posts and comments.
select u.user_id,u.username,
count(distinct p.post_id) as total_posts,
count(distinct c.comment_id)as total_comments,
count(distinct p.post_id) + count(distinct c.comment_id) as total_activity
from users u left join posts p
on p.user_id = u.user_id left join comments c 
on u.user_id = c.user_id
group by u.user_id,u.username
order by total_activity desc
limit 10;

-- Q2
-- Find top 10 posts with most likes and username.
select p.post_id,u.username,
count(distinct l.like_id) as total_likes
from posts p left join users u
on p.user_id = u.user_id left join likes l
on p.post_id = l.post_id
group by p.post_id,u.username
order by total_likes desc
limit 10;

-- Q3
-- Find top 5 countries by average engagement (likes per post).
select u.country,
count(distinct l.like_id) / count(distinct p.post_id) avg_likes_per_post
from users u join posts p
on u.user_id = p.user_id 
left join likes l
on p.post_id = l.post_id
group by u.country
order by avg_likes_per_post desc
limit 5;



-- Q4
-- Discover trending hashtags (used in >20 posts) ,Find hashtags used in more than 20 posts.
select* from hashtags;
select * from posts;
select h.tag_name ,
count(distinct ph.post_id) post_count
from hashtags h join post_hashtags ph
on h.hashtag_id = ph.hashtag_id join posts p 
on p.post_id =ph.post_id
group by h.tag_name
having count(distinct ph.post_id) > 20
order by post_count;

-- Q5
-- Identify top influencers (users with most followers).,Find users with maximum followers.
select u1.username, count(u2.user_id) as follower_count 
from users u1 join users u2
on u1.user_id = u2.user_id join followers f
on u2.user_id = f.user_id
group by u1.user_id, u1.username
order by follower_count desc
limit 1;

-- Q6
-- Find users who follow others but never like or comment.
select distinct u.user_id, u.username from users u
where exists (
           select f.user_id from followers f
           where u.user_id = f.follower_user_id
           )
           and not exists (
                 select l.user_id from likes l
                 where l.user_id = u.user_id
                 )
			and not exists(
					select c.user_id from comments c
					 where c.user_id = u.user_id);

-- Q7                  
-- Find hashtags with the highest engagement (likes + comments).
select h.tag_name,
count(distinct l.like_id)+count(distinct c.comment_id) as total_engagement
from hashtags h join post_hashtags ph
on h.hashtag_id = ph.hashtag_id join posts p
on ph.post_id = p.post_id left join likes l
on p.post_id = l.post_id left join comments c 
on p.post_id = c.post_id
group by h.hashtag_id,h.tag_name
order by total_engagement desc;

-- Q8
-- Find the busiest hours or days for posting activity.
select
    (select hour(created_at) from posts
     group by hour(created_at)
     order by count(*) desc
     limit 1) as busiest_hour,

    (select count(*) from posts
     group by hour(created_at)
     order by count(*) desc
     limit 1) as total_posts_in_hour,

    (select dayname(created_at) from posts
     group by dayname(created_at)
     order by count(*) desc
     limit 1) as busiest_day,

    (select count(*) from posts
     group by dayname(created_at)
     order by count(*) desc
     limit 1) as total_posts_in_day;

-- Q9
-- Identify inactive users (no posts, likes, or comments).
select u.user_id,u.username as inactive_user
from users u left join posts p 
on u.user_id = p.user_id left join likes l 
on u.user_id = l.user_id left join comments c
on u.user_id = c.user_id 
where p.post_id is null
and l.like_id is null
and c.comment_id is null;

-- Q10
-- find countries with most followed users.
select u.country,
count(distinct f.user_id) total_followed_users
from users u join followers f
on u.user_id = f.user_id
group by u.country
order by total_followed_users desc
limit 5;

-- Bonus Challenges

-- Q1
-- Calculate engagement rate = (likes + comments) / posts.
select
    (select count(*) from likes) + (select count(*) from comments) as total_engagement,
    (select count(*) from posts) as total_posts,
    ((select count(*) from likes) + (select count(*) from comments)) 
		/ (select count(*) from posts) as engagement_rate;

-- Q2
-- Identify mutual followers.
select f1.user_id as user_1, f2.user_id as user_2,
    f1.follower_user_id as mutual_follower
from followers f1 join followers f2
on f1.follower_user_id = f2.follower_user_id and f1.user_id < f2.user_id;

-- Q3
-- Find most used hashtags by top 5 influencers.
select h.tag_name, count(ph.post_id) as total_usage
from hashtags h join post_hashtags ph
on h.hashtag_id = ph.hashtag_id join posts p
on ph.post_id = p.post_id
where p.user_id in (
    select user_id
    from (
        select user_id from followers
        group by user_id
        order by count(follower_user_id) desc
        limit 5
    ) as top5_influencers
)
group by h.hashtag_id, h.tag_name
order by total_usage desc;

-- Q4
-- Create a country-wise engagement leaderboard.
select u.country,
    count(distinct p.post_id) as total_posts,
    count(distinct l.like_id) as total_likes,
    count(distinct c.comment_id) as total_comments,
    (count(distinct l.like_id) + count(distinct c.comment_id)) 
		/ count(distinct p.post_id) as engagement_rate
from users u left join posts p
on u.user_id = p.user_id left join likes l
on p.post_id = l.post_id left join comments c
on p.post_id = c.post_id
group by u.country
order by engagement_rate desc;