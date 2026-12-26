create database hr_2;
use hr_2;
create table Departments(
Dept_id int primary key,
Dept_name varchar(50),
Location varchar(50),
Budget decimal(10,2)
);
create table hr_2.Employees(
Emp_id int primary key,
Emp_name varchar(50),
Dept_id int ,
Manager_id int,
Salary decimal(10,2),
Hire_date date
);
create table hr_2.Projects(
Proj_id int ,
Proj_name varchar(50),
Emp_id int primary key,
Hours_worked int,
Status Varchar(50)
);
Insert into Departments(Dept_id, Dept_name,Location,Budget)
values
(10,'Engineering','Bengaluru',1500000),
(20,'Data Science','Hyderabad',1200000),
(30,'Human Resources','Mumbai',500000),
(40,'Marketing','Delhi',800000);

insert into Employees(Emp_id,Emp_name,Dept_id,Manager_id,Salary, Hire_date)
values
(101,'Aarav Sharma',10,null,95000,'2021-03-15'),
(102,'Priya Verma',10,101,78000,'2022-07-01'),
(103,'Rohan Mehta',20,null,105000,'2020-11-10'),
(104,'Sneha Nair',20,103,82000,'2023-01-20'),
(105,'Vikram Singh',30,null,65000,'2021-09-05'),
(106,'Ananya Iyer',10,101,72000,'2023-06-12'),
(107,'Kabir Das',40,null,70000,'2022-02-18');
insert into Projects(Proj_id,Proj_name,Emp_id,Hours_worked,Status)
values
(501,'Cloud Migration',101,120,'Completed'),
(502,'Cloud Migration',102,145,'Completed'),
(503,'Chum Prediction',103,90,'Active'),
(504,'Chum Prediction',104,110,'Active'),
(505,'Brand Revamp',107,60,'Pending');




