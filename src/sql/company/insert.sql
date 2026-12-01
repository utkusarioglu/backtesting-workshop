\c postgres
DROP TABLE company;
CREATE DATABASE company;
\c company

-- Create departments table
CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL,
    budget DECIMAL(12, 2)
);

-- Create employees table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    salary DECIMAL(10, 2),
    department_id INT REFERENCES departments(department_id),
    hire_date DATE
);

-- Create projects table (for many-to-many relationship)
CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    start_date DATE,
    end_date DATE
);

-- Create junction table for employees-projects relationship
CREATE TABLE employee_projects (
    employee_id INT REFERENCES employees(employee_id),
    project_id INT REFERENCES projects(project_id),
    hours_worked DECIMAL(5, 2),
    PRIMARY KEY (employee_id, project_id)
);

-- Create a table with JSON data for LATERAL JSON examples
CREATE TABLE customer_orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    items JSONB  -- Array of items in JSON format
);

-- Insert departments
INSERT INTO departments VALUES 
(1, 'Engineering', 1000000.00),
(2, 'Marketing', 800000.00),
(3, 'Sales', 1200000.00),
(4, 'HR', 600000.00);

-- Insert employees
INSERT INTO employees VALUES
(101, 'Alice Johnson', 95000.00, 1, '2020-03-15'),
(102, 'Bob Smith', 85000.00, 1, '2019-07-22'),
(103, 'Carol Williams', 110000.00, 1, '2018-05-10'),
(104, 'David Brown', 75000.00, 2, '2021-01-30'),
(105, 'Eve Davis', 90000.00, 2, '2020-11-05'),
(106, 'Frank Miller', 105000.00, 3, '2019-09-18'),
(107, 'Grace Wilson', 80000.00, 3, '2021-02-14'),
(108, 'Henry Moore', 70000.00, 3, '2022-04-01'),
(109, 'Ivy Taylor', 88000.00, 4, '2020-08-12');

-- Insert projects
INSERT INTO projects VALUES
(1001, 'Website Redesign', '2023-01-15', '2023-06-30'),
(1002, 'Mobile App Development', '2023-02-01', '2023-12-31'),
(1003, 'Market Research', '2023-03-10', '2023-05-20'),
(1004, 'Employee Training', '2023-01-05', '2023-12-31');

-- Insert employee projects
INSERT INTO employee_projects VALUES
(101, 1001, 120.5),
(101, 1002, 80.0),
(102, 1001, 95.5),
(103, 1002, 150.0),
(104, 1003, 75.0),
(105, 1003, 60.5),
(106, 1004, 40.0),
(107, 1004, 35.5),
(108, 1004, 25.0),
(109, 1004, 50.0);

-- Insert customer orders with JSON data
INSERT INTO customer_orders VALUES
(5001, 3001, '2023-05-10', 
 '[{"product_id": "A100", "name": "Laptop", "price": 999.99, "quantity": 1},
   {"product_id": "A205", "name": "Mouse", "price": 19.99, "quantity": 2}]'),
(5002, 3001, '2023-06-15',
 '[{"product_id": "B500", "name": "Monitor", "price": 249.99, "quantity": 1},
   {"product_id": "A205", "name": "Mouse", "price": 19.99, "quantity": 1}]'),
(5003, 3002, '2023-06-20',
 '[{"product_id": "C100", "name": "Keyboard", "price": 49.99, "quantity": 3}]');
