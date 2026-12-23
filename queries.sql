-- Query 1: 

select
    b.id as booking_id,
    u.name as attendee_name,
    e.id as event_id,
    e.title as event_title,
    b.tickets_booked,
    b.total_price,
    b.status
from bookings as b
inner join users as u
    on b.attendee_id = u.id
inner join events as e
    on b.event_id = e.id
order by b.id asc;


-- Query 2:

select
    e.id as event_id,
    e.title,
    e.category
from events as e
where not exists (
    select 1
    from bookings AS b
    where b.event_id = e.id
)
order by e.id asc;


-- Query 3:

select
    e.id as event_id,
    e.title,
    e.available_seats,
    e.price
from events as e
where e.category = 'tech'
    and e.available_seats > 0
    and e.date >= TIMESTAMP '2027-02-01 09:00:00'
order by e.date asc, e.id asc;


-- Query 4:

select
    e.id as event_id, 
    e.title,
    count(b.id) as confirmed_bookings,
    sum(b.tickets_booked) as tickets_sold,
    sum(b.total_price) as revenue
from events as e
inner join bookings as b
    on e.id = b.event_id
where b.status = 'confirmed'
group by e.id, e.title
having count(b.id) > 2
order by revenue desc, e.id asc;