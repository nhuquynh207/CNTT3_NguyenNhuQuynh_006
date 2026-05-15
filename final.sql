
create database school_management;
use school_management;

-- PHẦN 1: DDL – THIẾT KẾ CSDL

-- Tạo bảng
create table Courses (
	course_id int primary key auto_increment,
    course_name varchar(100) not null,
    course_code varchar(20) not null unique,
    department varchar(50) not null,
    creation_date date 
);

create table Students(
	student_id int primary key auto_increment,
	full_name varchar(100) not null,
    major varchar(100) not null,
    phone_number varchar(15) not null unique,
	gpa float default 4.0
);

create table Enrollments(
	enrollment_id int primary key auto_increment,
    course_id int,
    foreign key (course_id) references Courses(course_id) ,
    student_id int,
    foreign key (student_id) references Students(student_id) ,
    enroll_time datetime not null,
    credits int check(credits>0),
    status enum('Pending','Completed', 'Dropped')
);

create table Enrollment_details(
	detail_id int primary key auto_increment,
    enrollment_id int,
	foreign key (enrollment_id) references Enrollments(enrollment_id) ,
    
    attendance_check varchar(100) not null,
	detail_date datetime default current_timestamp

);

create table Academic_logs(
	log_id int primary key,
    detail_id int,
    foreign key (detail_id) references Enrollment_details(detail_id),
    student_id int,
    foreign key (student_id) references Students(student_id) ,
    log_time datetime not null,
    note varchar(255)
);

-- PHẦN 2: DML – INSERT, UPDATE, DELETE

-- Câu 1 – INSERT (15 điểm)
-- Viết câu lệnh chèn dữ liệu cho các bảng, sử dụng chính xác dữ liệu mẫu sau:

insert into Courses
values
	(1,	'Lập trình Java','JAVA01','CNTT',	'2023-12-03'),
	(2,	'Cấu trúc dữ liệu','DSA02',	'Khoa học máy tính'	,'1996-11-25'),
	(3,	'Cơ sở dữ liệu','SQL03','CNTT','2001-07-08'),
	(4,	'Mạng máy tính','NET04','Truyền thông','1998-01-19'),
	(5,	'Trí tuệ nhân tạo',	'AI05','Khoa học máy tính','2000-09-30');
    
insert into Students
values
	(1,'Nguyễn Văn Hải','Hệ thống TT','0931112223',3.8),
	(2,'Trần Thu Hà','Kỹ thuật PM','0932223334',4.0),
	(3,'Lê Quốc Tuấn','An toàn TT','0933334445',3.6),
	(4,'Phạm Minh Châu','Dữ liệu lớn','0934445556',3.9),
	(5,'Hoàng Gia Bảo','Kỹ thuật PM','0935556667',3.7);


insert into Enrollments
values
	(7001,1,1,'2024-05-20 08:00',3,'Pending'),
	(7002,2,2,'2024-05-20 09:30',4,'Completed'),
	(7003,3,3,'2024-05-20 10:15',3,'Pending'),	
	(7004,4,5,'2024-05-21 07:00',3,'Completed'),
	(7005,5,4,'2024-05-21 08:45',4,'Dropped');
    
insert into Enrollment_details
values
	(8001,7002,'Đủ điều kiện thi','2024-05-20 10:00'),
	(8002,7004,'Vắng 1 buổi','2024-05-21 08:00'),
	(8003,7001,'Đang học','2024-05-20 09:00'),
	(8004,7003,'Nghỉ phép','2024-05-20 11:00'),
	(8005,7005,'Không đi học','2024-05-21 09:00');

insert into academic_logs
values
	(1,8003,1,'2024-05-20 09:05','Bắt đầu lớp học'),
	(2,8001,2,'2024-05-20 10:05','Hoàn tất môn học'),
	(3,8004,3,'2024-05-20 11:10','Đang sắp xếp lịch bù'),
	(4,8002,5,'2024-05-21 08:10','Chờ phê duyệt điểm'),
	(5,8005,4,'2024-05-21 09:05','Hủy do vắng quá số buổi');

-- Câu 2 – UPDATE & DELETE 
-- 1.	Viết câu lệnh tăng thêm 1 tín chỉ (credits) cho các bản ghi đăng ký học thỏa mãn đồng thời:
-- ○	Có trạng thái “Completed”.
-- ○	Thuộc môn học có năm tạo (creation_date) < 2000.
set sql_safe_updates = 0;
update Enrollments 
set credits = credits + 1
where status = 'Completed' 
	and course_id = (select c.course_id 
    from Enrollments e
    join Courses c 
    on c.course_id = e.course_id
    where c.creation_date < '2000-1-1') ;
    
-- 2.	Viết câu lệnh xóa các bản ghi trong academic_logs thỏa mãn:
-- ○	Có log_time trước ngày 20/05/2024.

delete from Academic_logs
where log_time < '2024-05-20';

-- PHẦN 3: TRUY VẤN CƠ BẢN 
-- Câu 1 (5 điểm): Liệt kê các thông tin sinh viên gồm full_name, major và gpa của những sinh viên có điểm GPA lớn hơn 3.8 hoặc thuộc chuyên ngành “Kỹ thuật PM”.

select full_name, major,gpa
from Students
where gpa > 3.8 or major = 'Kỹ thuật PM';

-- Câu 2 (5 điểm): Liệt kê các thông tin môn học gồm course_name và course_code của những môn học có ngày tạo trong khoảng từ 1998-01-01 đến 2001-12-31 và mã học phần bắt đầu bằng “A”.

select 
	course_name,
    course_code 
from Courses
where (creation_date between '1998-01-01' and '2001-12-31') 
	  and course_code like 'A%';
      
-- Câu 3 (5 điểm): Liệt kê các bản ghi đăng ký học gồm enrollment_id, enroll_time và credits, trong đó danh sách được sắp xếp theo số tín chỉ (credits) giảm dần và chỉ hiển thị 2 bản ghi ở trang thứ hai.
select 
	enrollment_id, 
    enroll_time,
    credits
from enrollments
order by credits desc
limit 2 offset 2;

-- PHẦN 4: TRUY VẤN NÂNG CAO 
-- Câu 1 (5 điểm): Liệt kê các thông tin xử lý học vụ gồm tên môn học, họ tên sinh viên, chuyên ngành, số tín chỉ và thời gian đăng ký, với dữ liệu được lấy từ các bảng liên quan trong hệ thống.
select 
	c.course_name,
    s.full_name,
    s.major,
    e.credits,
    e.enroll_time
from Students s
join Enrollments e on s.student_id = e.student_id
join Courses c on c.course_id = e.course_id;

-- Câu 2 (5 điểm): Liệt kê các thông tin sinh viên gồm họ tên sinh viên và tổng số tín chỉ mà sinh viên đó đã tích lũy (chỉ tính các đăng ký trạng thái Completed), chỉ hiển thị những sinh viên có tổng số tín chỉ lớn hơn 120.
select 
	s.full_name,
    sum(e.credits) as total_credits
from Students s
join Enrollments e on s.student_id = e.student_id
where status = 'Completed'
group by e.student_id
having sum(e.credits) > 120;

-- Câu 3 (5 điểm): Liệt kê các thông tin sinh viên gồm student_id, full_name và gpa của những sinh viên có điểm trung bình (GPA) cao nhất.
select 
	student_id,
    full_name, 
    gpa
from Students 
where gpa > (
	select avg(gpa)
    from Students
);

-- PHẦN 5: INDEX & VIEW 
-- Câu 1 (5 điểm): Tạo một chỉ mục (index) trên bảng enrollments dựa trên hai thông tin là trạng thái học và số tín chỉ nhằm phục vụ việc tối ưu truy vấn.

create index idx_enrollments
on enrollments(status,credits);

-- Câu 2 (5 điểm): Tạo một khung nhìn (view) dữ liệu hiển thị họ tên sinh viên, tổng số môn học đã đăng ký và tổng số tín chỉ mà sinh viên đó đã tích lũy, trong đó không tính các môn bị hủy (Dropped).
create view view_infor_students 
as select 
	s.full_name,
    count(e.course_id) as total_count,
    sum(e.credits) as total_credits
from Students s
join Enrollments e on s.student_id = e.student_id
where e.status <> 'Dropped'
group by e.course_id,e.student_id;

-- PHẦN 6: TRIGGER 
drop trigger after_update_enrollments;
DELIMITER $$

create trigger after_update_enrollments
after update on Enrollments
for each row

begin 
	if new.status = 'Completed' then 
		insert into academic_logs
		value(log_id,detail_id,old.student_id,current_timestamp,'Course completed');
	end if;
end $$

DELIMITER ;

-- test case
update Enrollments
set status = 'Completed'
where enrollment_id = 7003;

-- Câu 2 (5 điểm): Viết một trigger sao cho khi thêm mới một bản ghi vào bảng enrollments có trạng thái Completed thì hệ thống tự động tăng điểm trung bình GPA của sinh viên tương ứng trong bảng students thêm 0.1, nhưng đảm bảo điểm GPA không vượt quá 4.0.

DELIMITER $$

create trigger after_insert_enrollment
after insert on Enrollments

for each row

begin

	if new.status = 'Completed' then
		update Students 
        set gpa = gpa + 0.1
        where student_id = new.student_id;
		end if;
end $$

DELIMITER ;

-- PHẦN 7: STORED PROCEDURE 

DELIMITER $$

create procedure result_student(
	in stu_id int,
    out message_text varchar(100)
)
begin
	declare total_credits int;
    select sum(credits) into total_credits
    from Enrollments
    group by student_id;
    
    if total_credits > 100 then 
		set message_text = 'Excellent progress';
	elseif total_credits = 100 then 
		set message_text ='Target met';
	else
		set message_text ='Normal progress';
	end if;
end $$

DELIMITER ;



