create database rapPhim;
use rapPhim;

create table Movies (
	movie_id varchar(5) primary key,
    title varchar(150) not null unique,
    genre varchar(50) not null,
    duration int not null check (duration > 0),
    ticket_price decimal(10, 2) not null,
    status varchar(20) not null default 'Coming Soon'
);

create table Customers (
	customer_id varchar(5) primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
	phone varchar(15) not null,
    customer_type varchar(50)
);

create table Bookings (
	booking_id int primary key auto_increment,
    movie_id varchar(5),
    customer_id varchar(5),
    booking_date date not null,
    seat_number varchar(10)
);

create table Payments (
	payment_id int primary key auto_increment,
    booking_id int not null,
    amount decimal(10, 2) not null,
    payment_method varchar(50) not null
);

alter table Movies
add release_year int not null;

-- chen du lieu
insert into Movies (movie_id, title, genre, duration, ticket_price, status, release_year)
values 
('V01', 'Lật Mặt 7', 'Gia đình', 138, 100000.00, 'Showing', 2024),
('V02', 'Dune 2', 'Hành động', 166, 120000.00, 'Ended', 2024),
('V03', 'Conan 27', 'Hoạt hình', 110, 90000.00, 'Showing', 2024),
('V04', 'Mai', 'Tâm lý', 131, 100000.00, 'Ended', 2024),
('V05', 'Joker 2', 'Tâm lý', 138, 150000.00, 'Showing', 2024);

insert into Customers (customer_id, full_name, email, phone, customer_type)
values 
('C01', 'Phạm Minh Tuấn', 'tuan.pm@gmail.com', '0912223344', 'VIP'),
('C02', 'Nguyễn Thu Thủy', 'thuy.nt@gmail.com', '0987778899', 'Standard'),
('C03', 'Trần Trung Kiên', 'kien.tt@gmail.com', '0944556677', 'Student'),
('C04', 'Hoàng Bảo Yến', 'yen.hb@gmail.com', '0966112233', 'Standard'),
('C05', 'Ngô Quang Huy', 'huy.nq@gmail.com', '0977889900', 'VIP');

insert into Bookings (movie_id, customer_id, booking_date, seat_number)
values 
('V01', 'C01', '2025-11-10', 'A12'),
('V03', 'C03', '2025-11-12', 'B05'),
('V05', 'C05', '2025-11-15', 'F01'),
('V01', 'C02', '2025-12-01', 'A13'),
('V03', 'C01', '2025-12-05', 'C10'),
('V05', 'C04', '2025-12-10', 'G08');

insert into Payments (booking_id, amount, payment_method)
values
( 1, 100000.00, 'Ví điện tử'),
( 2, 90000.00, 'Tiền mặt'),
( 3, 150000.00, 'Thẻ');

-- update / delete

update Customers
set customer_type = 'VIP'
where customer_id = 'C02';

set sql_safe_updates = 0;
update Movies
set ticket_price = ticket_price * 0.5
where genre = 'Tâm lý';

delete from Payments
where amount < 100000.00;

update Movies
set status = 'Ended'
where release_year < 2024;

update Bookings
set seat_number = 'S00'
where customer_id = 'C01' and month(booking_date ) = 11 and year(booking_date) = 2025;

-- Truy vấn dữ liệu

-- 1.Liệt kê phim có giá vé từ 80,000 đến 120,000.
select movie_id, title, genre, duration, ticket_price, status, release_year
from Movies
where ticket_price between 80000.00 and 120000.00;

-- 2.Lấy full_name, email của khách hàng họ 'Nguyễn'
select full_name, email 
from Customers
where full_name like '%Nguyễn%';

-- 3.Hiển thị title, genre, sắp xếp theo duration giảm dần.
select title, genre
from Movies
order by duration desc;

-- 4. Lấy ra 3 bộ phim mới nhất (theo release_year).
select movie_id, title, genre, duration, ticket_price, status, release_year
from Movies
where release_year >= 2024 ;

-- 5. Hiển thị đơn đặt vé diễn ra trong tháng 11/2025
select movie_id, customer_id, booking_date, seat_number
from Bookings
where month(booking_date) = 11 and year(booking_date) = 2025;

-- 6. Tìm phim có tên bắt đầu bằng 'L' hoặc kết thúc bằng 'i'.
select movie_id, title, genre, duration, ticket_price, status, release_year
from Movies
where title like 'L%' or title like '%i';

-- 7. Lấy đơn đặt vé từ ngày '2025-11-01' đến '2025-12-15'.
select movie_id, customer_id, booking_date, seat_number
from Bookings
where booking_date between '2025-11-01' and '2025-12-15';

-- 8.Sắp xếp danh sách khách hàng theo tên (A-Z)
select customer_id, full_name, email, phone, customer_type
from Customers
order by full_name desc;

-- Truy vấn nâng cao

-- 1. Hiển thị thông tin đặt vé của khách hàng loại 'VIP
select c.full_name, c.customer_type, b.booking_id, b.movie_id, b.customer_id, b.booking_date, b.seat_number
from Bookings b
inner join Customers c
on b.customer_id = c.customer_id
where c.customer_type = 'VIP';

-- 2. Thống kê mỗi thể loại có bao nhiêu bộ phim
select genre, count(movie_id) as so_luong_phim
from Movies
group by genre;

-- 3. Liệt kê khách hàng và tổng số lần đặt vé (hiển thị cả người chưa đặt)
select c.customer_id, c.full_name, count(b.booking_id) as so_lan_dat
from Customers c
left join Bookings b
on c.customer_id = b.customer_id
group by c.customer_id, c.full_name;

-- 4. Tìm các bộ phim chưa từng được đặt vé
select m.movie_id, m.title
from Movies m
left join Bookings b
on m.movie_id = b.movie_id
where b.movie_id is null;

-- 5. Tính tổng số tiền mỗi khách đã thanh toán
select c.customer_id, c.full_name, sum(p.amount) as tong_tien
from Customers c
inner join Bookings b on c.customer_id = b.customer_id
inner join Payments p on b.booking_id = p.booking_id
group by c.customer_id, c.full_name;

-- 6. Hiển thị tên khách đã đặt trên 2 bộ phim khác nhau
select c.customer_id, c.full_name, count(distinct b.movie_id) as so_phim
from Customers c
inner join Bookings b on c.customer_id = b.customer_id
group by c.customer_id, c.full_name
having count(distinct b.movie_id) > 2;

-- 7. Tìm khách đã đặt phim có giá vé cao nhất
select distinct c.customer_id, c.full_name
from Customers c
inner join Bookings b on c.customer_id = b.customer_id
inner join Movies m on b.movie_id = m.movie_id
where m.ticket_price = (
	select max(ticket_price) 
    from Movies
);



