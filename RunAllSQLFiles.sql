-- Create the database ‘Ghent-U05939898’
CREATE DATABASE "Team[15]DB";

-- Connect to the created database
\c "Team[15]DB";

-- Create.txt Files
--SQL DDL Statements, configured so that they could be copy and pasted sequentially into a database, all tables are available and are added on after the other to avoid linking issues between dependencies.

--Table to Create Customers 1 

CREATE TABLE CUSTOMERS ( --3NF Form
    CUSTOMER_ID     INTEGER GENERATED ALWAYS AS IDENTITY,
    DOB             DATE NOT NULL,
    FIRST_NAME      TEXT NOT NULL,
    LAST_NAME       TEXT NOT NULL,
    EMAIL           TEXT NOT NULL UNIQUE,
    PHONE           TEXT NOT NULL,
    ADDRESS         TEXT NOT NULL,
    REWARD_POINTS   INTEGER DEFAULT 0 CHECK (REWARD_POINTS >= 0), --Rewards are defaulted to start with 0
    JOIN_DATE       DATE DEFAULT CURRENT_DATE, --Default date joined would be set to the current date if joined today
    PRIMARY KEY (CUSTOMER_ID) --Primary key set to Customer_ID
);

CREATE TABLE MARKETS (
    MARKET_ID       INTEGER GENERATED ALWAYS AS IDENTITY,
    NAME            TEXT NOT NULL,
    STATE           CHAR(2) NOT NULL,
    POPULATION      INTEGER,
    SALES_TAX       NUMERIC(4,3) NOT NULL CHECK (SALES_TAX BETWEEN 1 AND 2),
    PRIMARY KEY (MARKET_ID)
);

CREATE TABLE RESTAURANTS (
    RESTAURANT_ID   INTEGER GENERATED ALWAYS AS IDENTITY,
    NAME            TEXT NOT NULL,
    CUISINE         TEXT NOT NULL,
    JOIN_DATE       DATE DEFAULT CURRENT_DATE, --Current Date would always be default for date
    ADDRESS         TEXT NOT NULL,
    MARKET_ID       INTEGER NOT NULL,
    PRIMARY KEY (RESTAURANT_ID),
    FOREIGN KEY (MARKET_ID) REFERENCES MARKETS (MARKET_ID) ON DELETE CASCADE --References the particular market the restaurant is part of
);

CREATE TABLE EMPLOYEES (
    EMPLOYEE_ID     INTEGER GENERATED ALWAYS AS IDENTITY,
    FIRST_NAME      TEXT NOT NULL,
    LAST_NAME       TEXT NOT NULL,
    ROLE            TEXT NOT NULL,
    MARKET_ID       INTEGER NOT NULL,
    EMAIL           TEXT NOT NULL UNIQUE,
    PHONE           TEXT NOT NULL,
    START_DATE      DATE DEFAULT CURRENT_DATE, --Start date if not entered then assumed to start today
    SALARY          NUMERIC(11,2) CHECK (SALARY >= 0), --Ensure that the salary is between 6 figures of precision and 2 figures of decimals
    PRIMARY KEY (EMPLOYEE_ID),
    FOREIGN KEY (MARKET_ID) REFERENCES MARKETS (MARKET_ID) ON DELETE CASCADE --Reference to Market that employee is associated with
);

CREATE TABLE PAYMENTS (
    PAYMENT_ID      INTEGER GENERATED ALWAYS AS IDENTITY,
    OWNER_ID        INTEGER NOT NULL ,
    TYPE            TEXT NOT NULL,
    PROVIDER        TEXT NOT NULL,
    IS_DEFAULT      BOOLEAN DEFAULT FALSE, --Is payment option the defaulted payment for items
    PRIMARY KEY (PAYMENT_ID),
    FOREIGN KEY (OWNER_ID) REFERENCES CUSTOMERS (CUSTOMER_ID) ON DELETE CASCADE
);

CREATE TABLE ORDERS (
    ORDER_ID        INTEGER GENERATED ALWAYS AS IDENTITY, 
    CUSTOMER_ID     INTEGER NOT NULL,
    RESTAURANT_ID   INTEGER NOT NULL,
    DRIVER_ID       INTEGER NOT NULL,
    PAYMENT_ID      INTEGER NOT NULL,
    POINTS_APPLIED  INTEGER DEFAULT 0 CHECK (POINTS_APPLIED >= 0),  --Default constraint that unless specified points applied to an order would be 0
    TIME_PLACED     TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL, --Timestamp for order placed should default to the current time
    TIME_RECEIVED   TIMESTAMP, 
    PRIMARY KEY (ORDER_ID),
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS (CUSTOMER_ID) ON DELETE CASCADE, --References the customer that placed the order
    FOREIGN KEY (RESTAURANT_ID) REFERENCES RESTAURANTS (RESTAURANT_ID) ON DELETE CASCADE,
    FOREIGN KEY (DRIVER_ID) REFERENCES EMPLOYEES (EMPLOYEE_ID) ON DELETE CASCADE,
    FOREIGN KEY (PAYMENT_ID) REFERENCES PAYMENTS (PAYMENT_ID) ON DELETE CASCADE
);

CREATE TABLE ITEMS (
    ITEM_ID         INTEGER GENERATED ALWAYS AS IDENTITY,
    NAME            TEXT NOT NULL,
    DESCRIPTION     TEXT NOT NULL,
    CATEGORY        TEXT NOT NULL,
    RESTAURANT_ID   INTEGER NOT NULL,
    -- All Item Contents can not ever be negative
    PRICE           NUMERIC(8,2) NOT NULL CHECK (PRICE >= 0),
    POINTS_WORTH    INTEGER NOT NULL CHECK (POINTS_WORTH >= 0),
    CALORIES        INTEGER NOT NULL CHECK (CALORIES >= 0),
    CARBOHYDRATES   INTEGER NOT NULL CHECK (CARBOHYDRATES >= 0),
    FAT             INTEGER NOT NULL CHECK (FAT >= 0),
    PROTEIN         INTEGER NOT NULL CHECK (PROTEIN >= 0),
    PRIMARY KEY (ITEM_ID),
    FOREIGN KEY (RESTAURANT_ID) REFERENCES RESTAURANTS (RESTAURANT_ID) ON DELETE CASCADE
);

CREATE TABLE REVIEWS (
    REVIEW_ID       INTEGER GENERATED ALWAYS AS IDENTITY,
    CUSTOMER_ID     INTEGER NOT NULL,
    SUBJECT         TEXT NOT NULL,
    RATING          NUMERIC(2,1) NOT NULL CHECK (RATING BETWEEN 0 AND 10),
    COMMENTS        TEXT,
    DATE_LEFT       TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL, --Defaulting time left to current time
    PRIMARY KEY (REVIEW_ID),
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS (CUSTOMER_ID) ON DELETE CASCADE
);

CREATE TABLE SUPPORT_TICKETS (
    TICKET_ID       INTEGER GENERATED ALWAYS AS IDENTITY,
    ORDER_ID        INTEGER NOT NULL,
    AGENT_ID        INTEGER NOT NULL,
    DATE_OPENED     TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    COMPLAINT       TEXT NOT NULL,
    COMMENTS        TEXT,
    STATUS          TEXT DEFAULT 'Open' NOT NULL, --Defaults to Open since individuals are assumed to be not addressed
    PRIMARY KEY (TICKET_ID),
    FOREIGN KEY (ORDER_ID) REFERENCES ORDERS (ORDER_ID) ON DELETE CASCADE,
    FOREIGN KEY (AGENT_ID) REFERENCES EMPLOYEES (EMPLOYEE_ID) ON DELETE CASCADE
);

CREATE TABLE VEHICLES (
    VEHICLE_ID      INTEGER GENERATED ALWAYS AS IDENTITY,
    OWNER_ID        INTEGER NOT NULL,
    MAKE            TEXT NOT NULL,
    MODEL           TEXT NOT NULL,
    COLOR           TEXT NOT NULL,
    PRIMARY KEY (VEHICLE_ID),
    FOREIGN KEY (OWNER_ID) REFERENCES EMPLOYEES (EMPLOYEE_ID) ON DELETE CASCADE
);

CREATE TABLE ORDERED_ITEMS (
    ORDER_ID        INTEGER NOT NULL,
    ITEM_ID         INTEGER NOT NULL,
    QUANTITY        INTEGER NOT NULL CHECK (QUANTITY > 0), --Has to be greater than zero to count as an ordered item
    PRICE_AT_ORDER  NUMERIC(5,2) NOT NULL CHECK (PRICE_AT_ORDER >= 0), --Ensure that the Price is greater than 0. (assuming some items could be free)
    SPECIAL_REQUESTS TEXT,
    ADDED_AT        TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL, --Always default added at to the current timestamp
    PRIMARY KEY (ORDER_ID, ITEM_ID), --Primary key is a composite key of order_id and item_id
    FOREIGN KEY (ORDER_ID) REFERENCES ORDERS (ORDER_ID) ON DELETE CASCADE, --When order ID is made it automatically deletes related rows in the child table
    FOREIGN KEY (ITEM_ID) REFERENCES ITEMS (ITEM_ID) ON DELETE CASCADE
);


-- Insert sample data
-- (Copy contents of Inserts.txt here)
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Jorey', 'Swiggs', '2002-09-19', 'jswiggs0@nytimes.com', '(555) 903-7271', '7 Shopko Parkway', 2470, '2022-11-09');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Quintus', 'Sekulla', '2021-12-16', 'qsekulla1@who.int', '(708) 481-6685', '52657 3rd Road', 23, '2023-07-27');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Jenna', 'di Rocca', '1996-10-15', 'jdirocca2@skype.com', '(144) 111-9539', '408 Kedzie Road', 1330, '2024-11-09');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Violet', 'Huggett', '2008-09-30', 'vhuggett3@paypal.com', '(690) 896-6284', '8 Weeping Birch Avenue', 2113, '2023-10-06');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Charles', 'Inmett', '2016-02-27', 'cinmett4@arizona.edu', '(714) 436-0299', '650 Bashford Drive', 781, '2024-02-03');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Minne', 'Tubble', '1993-03-13', 'mtubble5@chicagotribune.com', '(731) 838-2920', '906 High Crossing Hill', 94, '2023-03-16');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Brittney', 'Mendenhall', '1998-02-07', 'bmendenhall6@chicagotribune.com', '(321) 698-0110', '461 Sycamore Junction', 2228, '2024-05-28');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Kelvin', 'Giddins', '2006-10-26', 'kgiddins7@blogtalkradio.com', '(256) 146-4562', '5444 Declaration Lane', 2196, '2020-07-07');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Lorne', 'Sholem', '2007-08-07', 'lsholem8@si.edu', '(726) 103-5539', '35847 Artisan Lane', 807, '2024-04-25');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Joceline', 'Kirkby', '1996-08-17', 'jkirkby9@google.pl', '(360) 161-0853', '4229 Oak Drive', 284, '2021-08-06');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Sandy', 'Henrichsen', '2005-08-08', 'shenrichsena@tuttocitta.it', '(380) 247-9754', '4464 Columbus Point', 2740, '2021-03-18');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Colleen', 'Grishanin', '2012-11-13', 'cgrishaninb@dedecms.com', '(109) 107-0117', '78 South Park', 2104, '2021-07-19');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Lief', 'Brumbye', '2001-11-15', 'lbrumbyec@sitemeter.com', '(497) 321-9219', '19443 Fremont Trail', 1976, '2021-10-28');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Eadie', 'Fuller', '2011-09-05', 'efullerd@google.com.au', '(858) 738-0041', '86 Bobwhite Pass', 2833, '2023-06-02');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Selie', 'Biggadyke', '2004-06-14', 'sbiggadykee@dropbox.com', '(184) 163-3424', '6 Dahle Park', 2008, '2022-06-25');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Harrie', 'Gosford', '2009-04-27', 'hgosfordf@cdbaby.com', '(865) 149-3288', '05 Dahle Way', 2049, '2024-03-19');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Mord', 'Everley', '2007-01-13', 'meverleyg@google.es', '(318) 871-8975', '4 Gale Place', 220, '2024-11-20');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Donni', 'Barczewski', '2004-06-05', 'dbarczewskih@xing.com', '(169) 826-0875', '7 Columbus Circle', 2145, '2024-05-24');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Luciana', 'Riccardini', '1999-03-13', 'lriccardinii@addthis.com', '(716) 353-0588', '6883 Pankratz Street', 2155, '2021-08-25');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Buck', 'Dureden', '1999-03-23', 'bduredenj@microsoft.com', '(227) 850-4856', '74 Hoffman Circle', 474, '2022-02-28');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Clarissa', 'Raraty', '1995-08-04', 'craratyk@tripadvisor.com', '(442) 927-1341', '7 Meadow Vale Circle', 2493, '2022-10-24');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Jolyn', 'Dannohl', '2007-08-11', 'jdannohll@illinois.edu', '(434) 451-8833', '530 Buhler Trail', 1020, '2021-10-21');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Janean', 'Cammidge', '2020-04-11', 'jcammidgem@yandex.ru', '(975) 631-2418', '1 Dixon Park', 2842, '2022-08-17');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Mellie', 'O''Rudden', '2005-10-08', 'moruddenn@ed.gov', '(524) 768-1308', '85 Magdeline Hill', 82, '2024-03-15');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Elwood', 'Struther', '1998-03-19', 'estruthero@shinystat.com', '(824) 860-1152', '5284 Bayside Pass', 2192, '2021-03-08');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Xaviera', 'Sandal', '2002-07-12', 'xsandalp@hp.com', '(787) 209-4649', '16 Briar Crest Center', 746, '2023-12-14');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Marchelle', 'Filipov', '1999-04-07', 'mfilipovq@mapquest.com', '(402) 409-2729', '16654 Londonderry Center', 1379, '2021-10-01');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Elisabetta', 'Bloxham', '2005-10-19', 'ebloxhamr@oracle.com', '(291) 990-1681', '46710 Portage Way', 1494, '2023-11-02');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Haze', 'Parker', '2005-05-30', 'hparkers@joomla.org', '(912) 185-7695', '0 Butternut Center', 1650, '2022-01-04');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Rosaline', 'Revie', '2020-02-05', 'rreviet@upenn.edu', '(950) 728-7467', '5 Lillian Pass', 2990, '2021-08-16');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Abigael', 'Loverock', '1990-10-28', 'aloverocku@tumblr.com', '(576) 284-7307', '22 Mallard Crossing', 63, '2022-02-02');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Noelle', 'Elcombe', '2023-10-19', 'nelcombev@house.gov', '(534) 669-4022', '243 Rutledge Parkway', 2623, '2020-10-30');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Terencio', 'Swindells', '2017-02-15', 'tswindellsw@seesaa.net', '(943) 129-9905', '87 Eliot Terrace', 2927, '2022-08-23');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Leland', 'Wonham', '2023-04-04', 'lwonhamx@taobao.com', '(614) 922-4418', '25 Riverside Court', 1561, '2021-08-30');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Janenna', 'Brimblecombe', '1999-04-24', 'jbrimblecombey@t.co', '(867) 995-3327', '5646 Kingsford Trail', 2940, '2024-01-20');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Kipp', 'Atlay', '2023-11-22', 'katlayz@abc.net.au', '(254) 752-7186', '3 Straubel Park', 2648, '2023-06-29');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Paige', 'Landman', '2005-04-14', 'plandman10@vk.com', '(163) 149-5196', '5322 Ryan Park', 2090, '2022-11-11');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Urban', 'Seear', '1993-12-07', 'useear11@hexun.com', '(400) 513-9159', '00 Anthes Pass', 1807, '2023-10-18');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Iain', 'Hurkett', '1996-04-08', 'ihurkett12@slate.com', '(179) 443-5519', '70 Oakridge Alley', 1622, '2024-06-01');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Jaime', 'Arsey', '2000-09-22', 'jarsey13@eepurl.com', '(984) 966-0060', '27297 Montana Street', 2547, '2023-09-10');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Nevsa', 'Beedie', '2005-08-19', 'nbeedie14@netlog.com', '(478) 436-5064', '395 Carey Drive', 339, '2024-01-26');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Trisha', 'Hopkyns', '2012-06-20', 'thopkyns15@sciencedirect.com', '(785) 670-7591', '4728 Troy Terrace', 1219, '2022-05-12');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Berni', 'Koppe', '2007-07-07', 'bkoppe16@sourceforge.net', '(532) 867-1899', '00 Cottonwood Avenue', 1508, '2021-10-13');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Kristopher', 'Lowing', '2005-02-16', 'klowing17@usda.gov', '(171) 512-8801', '10 Melody Plaza', 1644, '2023-10-19');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Hortense', 'Casin', '2024-07-05', 'hcasin18@theglobeandmail.com', '(669) 525-6119', '824 Vera Crossing', 1220, '2020-07-28');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Valentijn', 'Tick', '2007-05-05', 'vtick19@weibo.com', '(477) 999-9238', '3 Loftsgordon Plaza', 2799, '2023-11-04');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Rodolph', 'Libero', '2015-08-06', 'rlibero1a@webeden.co.uk', '(635) 137-5483', '5 Chive Terrace', 1641, '2021-01-16');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Adelina', 'Muxworthy', '2017-07-23', 'amuxworthy1b@ow.ly', '(345) 795-4921', '27365 Rieder Place', 2944, '2021-11-18');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Colleen', 'Doale', '1992-03-18', 'cdoale1c@edublogs.org', '(320) 637-2441', '15 Arizona Plaza', 2372, '2020-06-22');
insert into CUSTOMERS (FIRST_NAME, LAST_NAME, DOB, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE) values ('Effie', 'Epsley', '2010-04-09', 'eepsley1d@google.ca', '(532) 887-8300', '254 Dahle Terrace', 2652, '2022-05-10');

INSERT INTO MARKETS (name, state, population, sales_tax)
VALUES ('Boston', 'MA', 653833, 1.063),
('New York', 'NY', 8258000, 1.089),
('Philadelphia', 'PA', 1551000, 1.080),
('Washington', 'DC', 678972, 1.060),
('Atlanta', 'GA', 510823, 1.089),
('Tampa', 'FL', 403364, 1.065),
('Orlando', 'FL', 320742, 1.065),
('Miami', 'FL', 455924, 1.070),
('Nashville', 'TN', 715884, 1.098),
('Chicago', 'IL', 2664000, 1.103);

insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Carmelinas', 'Italian', '2024-01-11', '307 Hanover St', 1);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('La Hacienda East Boston', 'Mexican', '2020-08-25','150 Meridian St #150', 1);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Tikki Masala', 'Indian', '2022-12-22', '3706 Washington St', 1);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Myers+Chang', 'Chinese', '2023-06-29', '1145 Washington St', 1);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Nagomi Izakaya', 'Japanese', '2024-11-11', '636 Beacon St Ste A', 1);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Boston Burger Company- Boylston St', 'American', '2023-08-19', '1100 Boylston St', 1);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Pad Thai Cafe', 'Thai', '2023-01-26', '6 Hemenway St', 1);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES('Olive Garden Italian Restaurant', 'Italian', '2024-02-01', '2 Times Sq', 2);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES('Cantina Rooftop', 'Mexican', '2022-10-28', '605 W 48th St', 2);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES('Bengal Tiger', 'Indian', '2021-12-01', '234 W 56th St', 2);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES('Golden Woks', 'Chinese', '2021-10-22', '159 Christopher St', 2);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES('Sushi Yasuda', 'Japanese', '2023-02-09', '204 E 43rd St', 2);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES('Shake Shack Herald Square', 'American', '2022-09-30', '1333 Broadway', 2);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES('LumLum', 'Thai', '2023-06-15', '404 W 49th St', 2);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Cucina Maria South Philly', 'Italian', '2022-08-01', '768 S 8th St', 3);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('QDOBA Mexican Eats', 'Mexican', '2022-10-04', '230 S 40th St #140', 3);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Saffron Indian Kitchen', 'Indian', '2022-04-21', '423 W Girard Ave', 3);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Sang Kee Peking Duck House', 'Chinese', '2023-07-06', '238 N 9th St', 3);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Zama', 'Japanese', '2024-06-17', '128 S 19th St', 3);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Craftsman Row Saloon', 'American', '2024-12-02', '112 S 8th St', 3);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Kalaya', 'Thai', '2023-12-08', '4 W Palmer St', 3);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Carmines- Washington DC', 'Italian', '2020-07-06', '425 7th St NW', 4);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Moes Southwest Grill', 'Mexican', '2021-02-12', '1275 First St NE', 4);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('The Bombay Club', 'Indian', '2022-03-09', '815 Connecticut Ave NW', 4);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Dumpling Hot Pot Beyond', 'Chinese', '2024-04-11', '1216 H St NE', 4);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Love, Makoto', 'Japanese', '2024-03-07', '200 Massachusetts Ave NW Suite 150', 4);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Shake Shack F Street', 'American', '2023-08-30', '800 F St NW', 4);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Siam House, Washington, D.C.', 'Thai', '2023-12-01', '3520 Connecticut Ave NW', 4);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Atalian', 'Italian', '2020-10-16', '60 Andrew Young International Blvd NE Suite B', 5);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Superica', 'Mexican', '2020-06-25', '99 Krog St NE', 5);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Chai Pani', 'Indian', '2023-03-24', '406 W Ponce de Leon Ave', 5);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Gus Dumplings', 'Chinese', '2022-11-02', '99 Krog St NE', 5);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Umi', 'Japanese', '2021-10-12', '3050 Peachtree Rd NW', 5);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('5Church Midtown', 'American', '2021-07-05', '1197 Peachtree St NE', 5);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Bangkok Station', 'Thai', '2024-08-28', '550 Pharr Rd NE', 5);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Ciccio Cali', 'Italian', '2020-09-09', '1902 S Dale Mabry Hwy', 6);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Green Lemon', 'Mexican', '2021-10-18', '915 S Howard Ave', 6);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Spice Kitchen', 'Indian', '2022-02-15', '11653 Countryway Blvd, Tampa, FL 33626', 6);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('P.F. Changs', 'Chinese', '2023-02-12', '219 WestShore Plaza', 6);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Koya', 'Japanese', '2021-11-26', '807 W Platt St', 6);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Berns Steak House', 'American', '2021-07-20', '1208 S Howard Ave', 6);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Thai Sweet Basil', 'Thai', '2023-05-31', '3875 Northdale Blvd', 6);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Adriatico Trattoria', 'Italian', '2024-10-11', '2417 Edgewater Dr', 7);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Don Julio Mexican Kitchen - Chickasaw', 'Mexican', '2023-09-25', '551 S Chickasaw Trail', 7);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Tamara Modern Indian Cuisine', 'Indian', '2023-03-06', '6801 Visitors Cir', 7);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Peters Kitchen Bistro', 'Chinese', '2020-06-17', '3914 E Colonial Dr', 7);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Kobe Japnese Steakhouse', 'Japanese', '2023-11-24', '5605 S Kirkman Rd', 7);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('The Hampton Social', 'American', '2024-02-27', '9101 International Dr', 7);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('At Siam Thai Cusine', 'Thai', '2021-06-11', '8957 International Dr', 7);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Pane e Vino', 'Italian', '2024-12-25', '1450 Washington Ave', 8);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Don Sombrero', 'Mexican', '2024-07-05', '808 Collins Ave', 8);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Urban Rrasoi - Kendall', 'Indian', '2021-11-19', '13720 SW 88th St', 8);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Ogawa', 'Chinese', '2023-05-04', '7223 NW 2nd Ave', 8);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Uchi Miami', 'Japanese', '2021-05-25', '252 NW 25th St', 8);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('The Tavern - American Restaurant in Miami Beach', 'American', '2021-09-30', '3720 Collins Ave Lobby', 8);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Asian Thai Kitchen', 'Thai', '2023-02-02', '3135 Grand Ave', 8);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('St.Vito Focacceria', 'Italian', '2024-08-22', '605 Mansion St', 9);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Titos Mexican Restaurant', 'Mexican', '2021-05-12', '303 31st Ave N Apartment 101', 9);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Bombay Palace Restaurant', 'Indian', '2020-07-10', '2912 West End Ave', 9);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Yaki House', 'Chinese', '2023-03-03', '2422 Elliston Pl', 9);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Ichigo Ichie', 'Japanese', '2020-12-09', '2031 Broadway', 9);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('The Finch', 'American', '2021-06-17', '111 10th Ave S #310', 9);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Aroi by Smiley Thai', 'Thai', '2020-08-05', '2700 Clifton Ave', 9);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Quartino Ristorante', 'Italian', '2022-08-01', '626 N State St', 10);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Vela Bar y Cocina', 'Mexican', '2021-11-26', '352 W Hubbard St', 10);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Rangoli Indian Cuisine', 'Indian', '2020-06-22', '1023 W Belmont Ave', 10);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Duck Duck Goat', 'Chinese', '2021-09-13', '857 W Fulton Market', 10);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('KOMO', 'Japanese', '2021-01-18', '738 W Randolph St', 10);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Cherry Circle Room', 'American', '2020-11-19', '12 S Michigan Ave', 10);
insert into RESTAURANTS (NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID) VALUES ('Opart Thai House - West Town', 'Thai', '2023-03-24', '1546 W Chicago Ave', 10);

insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Zola', 'Ovenden', 'Driver', 1, 'zovenden0@eatstoyou.com', '(690) 337-6830', '2024-09-01', 14972);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Edie', 'Lilburne', 'Driver', 1, 'elilburne1@eatstoyou.com', '(138) 742-5289', '2023-01-29', 50057);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Robena', 'Matchett', 'Driver', 1, 'rmatchett2@eatstoyou.com', '(125) 214-7391', '2023-11-23', 58499);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Garvin', 'Skep', 'Support Agent', 1, 'gskep3@eatstoyou.com', '(173) 362-0492', '2022-12-07', 32185);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Cristina', 'Bengall', 'Support Agent', 1, 'cbengall4@eatstoyou.com', '(746) 517-0156', '2021-01-09', 19759);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Minetta', 'Glading', 'Driver', 2, 'mglading5@eatstoyou.com', '(794) 956-7071', '2021-01-16', 32098);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Latia', 'Garshore', 'Driver', 2, 'lgarshore6@eatstoyou.com', '(677) 590-2751', '2022-03-12', 37852);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Nanci', 'Venard', 'Driver', 2, 'nvenard7@eatstoyou.com', '(285) 410-9031', '2021-09-28', 41834);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Susan', 'Morstatt', 'Support Agent', 2, 'smorstatt8@eatstoyou.com', '(634) 263-4826', '2024-06-23', 15436);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Sunny', 'Lorkin', 'Support Agent', 2, 'slorkin9@eatstoyou.com', '(703) 363-8167', '2022-11-22', 22093);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Elizabet', 'Lenin', 'Driver', 3, 'elenina@eatstoyou.com', '(995) 184-6107', '2024-11-17', 43216);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Loise', 'Siddon', 'Driver', 3, 'lsiddonb@eatstoyou.com', '(839) 890-8337', '2022-08-04', 55240);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Madella', 'People', 'Driver', 3, 'mpeoplec@eatstoyou.com', '(938) 884-1622', '2023-08-31', 51082);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Sheffy', 'Ayres', 'Support Agent', 3, 'sayresd@eatstoyou.com', '(438) 311-3270', '2021-09-18', 37224);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Willy', 'Trime', 'Support Agent', 3, 'wtrimee@eatstoyou.com', '(907) 648-9659', '2020-07-16', 16489);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Jacob', 'Mountain', 'Driver', 4, 'jmountainf@eatstoyou.com', '(263) 799-9307', '2024-11-08', 6213);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Ileana', 'Traill', 'Driver', 4, 'itraillg@eatstoyou.com', '(373) 119-6692', '2021-10-19', 43922);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Krista', 'Tessier', 'Driver', 4, 'ktessierh@eatstoyou.com', '(479) 257-5335', '2021-08-13', 59607);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Marthe', 'Bulfoy', 'Support Agent', 4, 'mbulfoyi@eatstoyou.com', '(284) 252-7822', '2020-08-28', 43006);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Linell', 'Dominichelli', 'Support Agent', 4, 'ldominichellij@eatstoyou.com', '(688) 184-5646', '2021-05-09', 19713);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Andras', 'Astlet', 'Driver', 5, 'aastletk@eatstoyou.com', '(781) 378-3251', '2022-12-26', 32746);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Rory', 'Heggie', 'Driver', 5, 'rheggiel@eatstoyou.com', '(258) 839-1998', '2021-04-18', 43576);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Blythe', 'Stobbe', 'Driver', 5, 'bstobbem@eatstoyou.com', '(307) 635-5489', '2021-06-11', 36832);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Lenore', 'Mitchard', 'Support Agent', 5, 'lmitchardn@eatstoyou.com', '(166) 924-4493', '2024-05-19', 27732);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Genny', 'MacGown', 'Support Agent', 5, 'gmacgowno@eatstoyou.com', '(842) 955-5607', '2023-03-12', 48785);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Analiese', 'Goghin', 'Driver', 6, 'agoghinp@eatstoyou.com', '(463) 419-4932', '2020-08-23', 12454);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Sela', 'Chipping', 'Driver', 6, 'schippingq@eatstoyou.com', '(773) 437-2216', '2020-12-13', 8270);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Artus', 'Jehu', 'Driver', 6, 'ajehur@eatstoyou.com', '(541) 655-1522', '2023-01-11', 44562);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Gare', 'Lowde', 'Support Agent', 6, 'glowdes@eatstoyou.com', '(275) 388-5916', '2024-07-05', 20425);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Jenilee', 'Bartoloma', 'Support Agent', 6, 'jbartolomat@eatstoyou.com', '(480) 387-8099', '2020-06-16', 50514);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Rochelle', 'Keelan', 'Driver', 7, 'rkeelanu@eatstoyou.com', '(138) 757-2140', '2022-06-06', 66148);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Hammad', 'Reddish', 'Driver', 7, 'hreddishv@eatstoyou.com', '(305) 957-5250', '2022-01-25', 55985);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Devonne', 'Farnsworth', 'Driver', 7, 'dfarnsworthw@eatstoyou.com', '(841) 351-5491', '2020-09-24', 27242);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Victor', 'Lantry', 'Support Agent', 7, 'vlantryx@eatstoyou.com', '(311) 259-8760', '2024-01-31', 59406);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Dixie', 'O''Roan', 'Support Agent', 7, 'doroany@eatstoyou.com', '(138) 546-9486', '2022-03-16', 5055);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Lurline', 'Tuplin', 'Driver', 8, 'ltuplinz@eatstoyou.com', '(854) 511-8214', '2020-12-29', 17164);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Natassia', 'Gawthrope', 'Driver', 8, 'ngawthrope10@eatstoyou.com', '(767) 392-5871', '2020-12-15', 47959);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Casper', 'Ivashnyov', 'Driver', 8, 'civashnyov11@eatstoyou.com', '(783) 690-9896', '2022-04-22', 22407);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Alden', 'Bicksteth', 'Support Agent', 8, 'abicksteth12@eatstoyou.com', '(935) 130-2447', '2024-01-13', 18591);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Hinda', 'Wollacott', 'Support Agent', 8, 'hwollacott13@eatstoyou.com', '(349) 192-5351', '2022-08-02', 59941);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Bettye', 'Rediers', 'Driver', 9, 'brediers14@eatstoyou.com', '(944) 909-0426', '2020-10-11', 31062);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Laurens', 'Daens', 'Driver', 9, 'ldaens15@eatstoyou.com', '(324) 382-6574', '2023-08-17', 46108);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Lelah', 'Saveall', 'Driver', 9, 'lsaveall16@eatstoyou.com', '(432) 740-0235', '2021-10-26', 20635);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Clementia', 'Dunster', 'Support Agent', 9, 'cdunster17@eatstoyou.com', '(658) 529-3773', '2021-08-14', 65560);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Emilio', 'Colmer', 'Support Agent', 9, 'ecolmer18@eatstoyou.com', '(817) 454-2856', '2024-09-07', 69009);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Coreen', 'Riteley', 'Driver', 10, 'criteley19@eatstoyou.com', '(458) 135-3364', '2024-09-12', 17536);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Suzanne', 'Da Costa', 'Driver', 10, 'sdacosta1a@eatstoyou.com', '(323) 459-1751', '2021-09-08', 44661);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Claiborne', 'Fley', 'Driver', 10, 'cfley1b@eatstoyou.com', '(632) 325-3903', '2024-11-01', 69003);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Huberto', 'Edmead', 'Support Agent', 10, 'hedmead1c@eatstoyou.com', '(196) 171-8323', '2021-09-28', 48371);
insert into EMPLOYEES (FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) values ('Brittne', 'Madelin', 'Support Agent', 10, 'bmadelin1d@eatstoyou.com', '(136) 806-7097', '2024-05-05', 33738);

INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (3, 'Credit Card', 'Visa', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (2, 'Debit Card', 'MasterCard', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (2, 'PayPal', 'PayPal', FALSE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (5, 'Credit Card', 'American Express', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (2, 'Apple Pay', 'Apple', FALSE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (2, 'Google Pay', 'Google', FALSE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (4, 'Credit Card', 'Discover', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (1, 'Debit Card', 'Visa', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (6, 'PayPal', 'PayPal', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (7, 'Credit Card', 'MasterCard', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (8, 'Debit Card', 'Visa', FALSE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (9, 'Credit Card', 'Visa', TRUE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (10, 'Credit Card', 'American Express', FALSE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (11, 'PayPal', 'PayPal', FALSE);
INSERT INTO PAYMENTS (OWNER_ID, TYPE, PROVIDER, IS_DEFAULT) VALUES (12, 'Debit Card', 'MasterCard', TRUE);

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (2, 5, 5, 2, 50, '2025-04-01 00:00:00', '2025-04-01 00:55:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (5, 4, 1, 4, 100, '2025-04-01 01:00:00', '2025-04-01 01:45:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (2, 1, 3, 3, 50, '2025-04-01 02:00:00', '2025-04-01 03:05:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (3, 2, 5, 3, 50, '2025-04-01 03:00:00', '2025-04-01 04:00:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (2, 1, 5, 5, 50, '2025-04-01 04:00:00', '2025-04-01 04:52:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (5, 5, 1, 4, 50, '2025-04-01 05:00:00', '2025-04-01 06:09:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (2, 2, 5, 4, 50, '2025-04-01 06:00:00', '2025-04-01 06:51:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (4, 1, 3, 2, 100, '2025-04-01 07:00:00', '2025-04-01 07:56:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1, 1, 4, 2, 0, '2025-04-01 08:00:00', '2025-04-01 09:07:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (2, 4, 1, 1, 0, '2025-04-01 09:00:00', '2025-04-01 10:16:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (2, 4, 2, 2, 0, '2025-04-02 10:00:00', '2025-04-02 10:49:00');

INSERT INTO ORDERS (CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (2, 1, 4, 4, 100, '2025-04-02 11:00:00', '2025-04-02 12:25:00');

insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Caesar', 'Romaine hearts, house caesar dressing, croutons, pecorino, marinated Sicilian white anchovy.', 'Sides & Salads', 1, 12, 600, 481, 23, 40, 10);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Mussels Bianco', 'Steamed wild mussels in a white wine, garlic, lemon, broth.', 'Appetizers', 1, 17, 850, 275, 8, 10, 25);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Garlic Shrimp in the Pan', 'Shrimp sauteed with razor sliced garlic, extra virgin olive oil, lemon.', 'Appetizers', 1, 18, 900, 230, 2, 16, 19);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Mimmos Baked Meatballs', 'Basil, tomato sauce, parmigiano.', 'Appetizers', 1, 14, 700, 405, 12, 32, 21);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Crazy Alfredo', 'Chicken, sausage, soppressata, sweet roasted red peppers, in a spicy alfredo sauce, fettuccine.', 'Pasta e Risotto', 1, 25, 1250, 1191, 71, 81, 46);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Frutti di Mare', 'Large shrimp, calamari, clams and mussels in a light fragrant tomato sauce with capellini.', 'Pasta e Risotto', 1, 35, 1750, 624, 37, 42, 24);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Tostones', 'Fried green plantains served with a side of house aioli.', 'Appetizers', 2, 9.1, 460, 245, 53, 6, 2);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Quesadilla', 'Grilled flour tortillas stuffed with shredded cheese, mushrooms, bell peppers, and sauteed onions. Served with sour cream, pico de gallo, and guacamole.', 'Mexican Specialties', 2, 19.5, 980, 700, 30, 35, 23);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Baja Style Fish Tacos', '2 fresh Cod tacos lightly fried in a Modelo beer batter topped with cabbage slaw, pico de gallo, lime crema, cilantro and served on a corn tortilla with house salsas.', 'Mexican Specialties', 2, 17.55, 880, 244, 18, 12, 16);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Hangover Veggie Soup', 'Chicken noodle Consume, hard poached eggs, potatoes, chayote squash, zucchini, carrots, and a touch of spice.', 'Soup', 2, 9.1, 460, 159, 26, 4, 6);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Carne Asada', 'Marinated steak grilled and seasoned to perfection. Served with rice, house salad, and beans.', 'Don Joses Favorites', 2, 24.05, 1200, 62, 0, 3, 7);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Coconut Soup', 'Coconut Flakes Cooked In Whole Milk & Lightly Seasoned.', 'Mulligatawany', 3, 4.49, 220, 243, 15, 19, 5);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Tandoori Chicken Wings', '6 pieces of chicken wings marinated in yogurt, lemon, herbs, and spices, cooked in a tandoor oven on skewers & served with blue cheese & hot sauce.', 'Appetizers', 3, 13.49, 670, 203, 0, 8, 31);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Butter Chicken', 'Boneless Chunks Of Chicken Cooked In Traditional Indian Clay Lathered With Tomato Gravy & Sauteed In Light Butter.', 'Chicken Entrees', 3, 19.99, 1000, 320, 28, 20, 4);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Lamb Dosa', 'Thin Crispy Crepe Made With Lentil & Rice Batter. Served With Coconut Chuttney & Sambhar.', 'South Indian Specialties', 3, 15.49, 770, 250, 30, 7, 13);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Shrimp Biryani', 'Shrimp Cooked With Herbs, Various Spices, & Basmati Rice.', 'Rice Specialties', 3, 19.99, 1000, 520, 62, 19, 28);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Deep-Fried Pork Cutlet', 'Tonkatsu sauce, miso mayo, furikake, pickled daikon.', 'Fish+Game', 4, 24, 1200, 461, 22, 27, 30);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Green Fried Rice', 'Broccoli + brussels, pomegranite, coconut.', 'Noodles+Rice', 4, 24, 1200, 300, 38, 11, 7);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Crispy Spring Rolls', 'Seasonal duck sauce.', 'Dim Sum-y Things', 4, 9, 450, 148, 19, 6, 4);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Mama Chang''s Pork + Chive Dumplings', 'Black pepper-scallion dipping sauce.', 'Dumplings, Buns + Soup', 4, 14, 700, 250, 15, 15, 13);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Hakka Eggplant', 'Thai basil, red pepper flake.', 'Vegetables', 4, 14, 700, 25, 6, 0, 1);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Aburi Salmon Belly', '2 pieces per order. With tomato salsa.', 'Aburi Sushi', 5, 10, 500, 481, 0, 31, 48);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Aburi Botan Ebbi', '2 pieces per order. With yuzu sauce, yuzu tobiko.', 'Aburi Sushi', 5, 20, 1000, 500, 10, 10, 10);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Spicy Edamame', 'Spicy bean paste.', 'Kitchen Appetizer', 5, 7.2, 360, 90, 7, 4, 9);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Negi-Toro Maki', 'Bluefin tuna belly, chives.', 'Classic Maki', 5, 16, 800, 110, 10, 4, 9);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Sashimi Trio', '3 pieces tuna, 3 pieces salmon, 3 pieces amberjack, seaweed salad, side of sushi rice.', 'Sushi Entrees(w. Miso Soup)', 5, 26, 1300, 328, 1, 15, 48);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Garlic Parm Wings', 'Garlic, parmesan cheese, butter.', 'Boneless Wings', 6, 17, 850, 700, 15, 30, 35);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Poutine Fries', 'Beef gravy, cheese curds.', 'Fries', 6, 13, 650, 950, 66, 57, 28);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Boston Burger', 'Lettuce, tomato, onion.', 'Burgers', 6, 14, 700, 250, 0, 15, 25);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Nashville Hot Chicken', 'Fried chicken, Nashville hot sauce, coleslaw, pickle chips, spicy ranch.', 'Sandwiches', 6, 17, 850, 280, 28, 10, 21);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Clam Chowda', 'With chopped bacon.', 'Appetizers', 6, 8, 400, 200, 13, 10, 6);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('A1 Spring Roll', 'Crispy wrap with vegetables, served with sweet chili sauce.', 'Appetizers', 7, 7.95, 400, 148, 19, 6, 4);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('S2 Tom Kah', 'Coconut soup with mushrooms, cilantro, and scallions.', 'Soups', 7, 6.95, 350, 244, 12, 19, 6);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('N4 Rad Nah', 'Flat rice noodles and Chinese broccoli in Thai gravy sauce.', 'Noodles', 7, 12.95, 650, 315, 34, 14, 13);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('F6 Pineapple FR', 'Chicken, shrimp, pineapple, rasin, egg, green peas, onions, scallions, carrots and touch of curry powder.', 'Fried Rice', 7, 11.95, 600, 362, 42, 15, 3);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('C2 Green Curry', '(Spicy) Green Peas eggplant, string beans, basil leaves, bamboo shoots and peppers.', 'Curry Entrees', 7, 15.95, 800, 379, 14, 31, 12);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Fried Mozzarella', 'Fried mozzarella cheese with marinara sauce.', 'Appetizers', 8, 12.99, 650, 835, 57, 51, 33);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Parmigiana', 'Two lightly fried parmesan-breaded chicken breasts with our homemade marinara and melted Italian cheeses. Served with a side of spaghetti.', 'Classic Entrees', 8, 25.99, 1300, 1020, 80, 51, 64);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Seafood Alfredo', 'Creamy, alfredo sauce made from scratch with ingredients like parmesan, cream, garlic and butter, tossed with fettuccine, sauteed shrimp and scallops.', 'Classic Entrees', 8, 28.79, 1440, 1450, 97, 93, 56);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('6 oz. Sirloin', 'Grilled 6 oz. sirloin* topped with garlic herb butter. Served with a side of fettuccine alfredo.', 'Classic Entrees', 8, 27.49, 1370, 980, 49, 62, 57);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Our Famous House Salad', 'Our Famous House Salad served with our signature Italian dressing (served on the size). Includes two breadsticks.', 'Soups, Salads, & Breadsticks', 8, 11.29, 560, 150, 13, 10, 3);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Clasico', 'Serrano, Onion, Cilantro, Lime & Tomato.', 'Starters', 9, 15, 750, 500, 10, 10, 10);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Queso Fundido', 'Oaxaca cheese, Chihuahua Cheese, Queso Fresco, Mushrooms, Poblano Peppers, Corn Tortilla Chips, Creamy Zucchini Sauce, Chile de Arbol sauce.', 'Antojitos', 9, 13, 650, 750, 7, 55, 40);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Enchiladas', 'Shredded Chicken, Corn, Tomatillo Sauce, Sour Cream, Queso Fresco, Red Onions, Avocado, Black Beans & Rice.', 'Entrees', 9, 22, 1100, 350, 25, 15, 18);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Carne Asada Fajitas', 'Grilled Skirt Steak, Poblano Peppers, Spring Onions, Mushrooms, Corn, Jalapenos, Chihuahua Cheese, Pico de Gallo, Creamy Zuchhini Sauce, Chile de Arbol Sauce, Flour Tortillas.', 'Entrees', 9, 35, 1750, 293, 25, 13, 19);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Birria', 'Braised Short Ribs, Mixed Chiles Tijuana Style, Monterey Jack Cheese, Onion, Cilantro, Consume.', 'Tacos', 9, 18, 900, 610, 21, 49, 22);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Butternut Squash Soup', 'Nutmeg, cinnamon, pepper.', 'Appetizers', 10, 5, 250, 125, 19, 2, 3);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Tikka Masala', 'Sauteed mixed veggies, tomato light cream sauce.', 'Vegetarian Entrees', 10, 18, 900, 313, 5, 13, 7);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Tandoori Chicken Tikka', 'Grilled, moist, un-saucy.', 'Chicken Entrees', 10, 19, 950, 312, 0, 15, 8);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Lamb Biryani', 'Long grain basmati rice meal, saffron, cloves, bay leaf.', 'Lamb Entrees', 10, 20, 1000, 642, 38, 37, 38);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Raita', 'Cool whipped cucumber yogurt.', 'Sides', 10, 6, 300, 125, 7, 6, 6);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Fried Scallops', 'Crispy fried scallops.', 'Specialties', 11, 6.5, 330, 31, 3, 1, 3);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Steamed Dumplings', 'Tender dumplings filled with a delicate balance of flavors steamed to perfection.', 'Appetizers', 11, 5.95, 300, 380, 36, 20, 14);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Fried Rice', 'Crispy chicken and vegetables in stir-fried rice.', 'Fried Rice', 11, 7.25, 360, 400, 40, 15, 18);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('House Special Lo Mein', 'Stir-fried noodles and vegetables, served in a light sauce.', 'Lo Mein', 11, 8.95, 450, 203, 34, 4, 8);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Moo Shu Pork', 'With 4 pancakes.', 'Chef Special', 11, 15.25, 760, 230, 10, 12, 20);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Edamame', 'Boiled green soybeans.', 'Appetizer', 12, 9.75, 490, 121, 14, 8, 18);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Ara Jiru', 'Shinshu miso with bone stock.', 'Soup', 12, 6.75, 340, 39, 0, 2, 5);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Salmon', 'Grilled with teriyaki sauce or salt.', 'Appetizer', 12, 17, 850, 169, 4, 6, 23);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Salad', 'Greens and dried baby jako sardine with ginger dressing.', 'Salad', 12, 11.5, 580, 50, 8, 1, 2);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Sushi Toku', '10 pieces and 1 roll selected by the chef.', 'Lunch', 12, 52.5, 2630, 117, 12, 8, 15);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('ShackBurger', 'A quarter-pound per patty of 100% Angus beef with American cheese, lettuce, tomato, and ShackSauce on a toasted potato bun.', 'Burgers', 13, 7.99, 400, 500, 26, 30, 0);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('SmokeShack', 'A quarter-pound per patty of 100% Angus beef with American cheese, applewood-smoked bacon, chopped cherry peppers, and ShackSauce on a toasted potato bun.', 'Burgers', 13, 9.49, 470, 570, 28, 35, 0);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Bites', 'Crispy, whole white-meat bites served with ranch, honey mustard or BBQ.', 'Chicken', 13, 5.99, 300, 300, 15, 19, 0);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Bacon Cheese Fries', 'Crispy crinkle cuts topped with our cheese sauce and applewood-smoked bacon.', 'Crinkle Cut Fries', 13, 6.99, 350, 840, 65, 52, 0);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Shack', 'Crispy, white-meat chicken breast over lettuce, pickles, and buttermilk herb mayo on a toasted potato bun.', 'Chicken', 13, 9.49, 470, 550, 34, 31, 0);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Tom Kha Kai', 'Thai coconut soup with chicken, cabbage, and mushroom.', 'Soup', 14, 12, 600, 325, 13, 28, 20);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Pad Thai', 'Rice noodles with egg, chive, shallot, bean curd, beansprout, peanuts.', 'Noodle', 14, 18, 900, 308, 29, 15, 16);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Khao Pad Tom Yum', 'Mix seafood fried rice with egg, mushroom, lemongrass, makrut leaf.', 'Fried Rice', 14, 24, 1200, 335, 10, 10, 10);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Moo Krob', 'Fried pork belly with tamarind sauce.', 'Appetizers', 14, 14, 700, 405, 7, 30, 25);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Crying Tiger', 'Grilled ribeye steak, marinated raw egg, garlic rice, fried shallot.', 'House Specials', 14, 30, 1500, 291, 0, 22, 23);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Cauliflower Wings', 'Buffalo or BBQ.', 'Appetizers', 20, 11, 550, 225, 23, 10, 8);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Mozzarella Sticks', 'Doritos crust, marinara.', 'Appetizers', 20, 14, 700, 288, 23, 17, 7);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Beyond Burger', '2 plant based patties, pico de gallo, iceberg, Martins potato roll.', 'Burgers', 20, 17, 850, 500, 10, 3, 15);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('French Dip', 'Chuck roast, provolone, pomegranite-molasses, au jus.', 'Sandwiches & Plates', 20, 14, 700, 550, 38, 23, 35);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Budding Chicken Alfredo', 'Alfredo sauce, chicken breast, fettucchini pasta, wild mushroom, orange carnation.', 'Sandwiches & Plates', 20, 17, 850, 1191, 71, 81, 46);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Garlic Bread Parmigiana', 'Topped w/ Garlic Herb Butter.', 'Appetizers', 22, 24.95, 1250, 210, 25, 9, 7);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Lasagna', 'Ground Beef & Veal Layered w/ Three-Cheese Baked & Topped with our Marinara Sauce.', 'Pasta', 22, 41.95, 2100, 602, 35, 32, 44);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Veal Saltimbocca', 'Thin Sliced Veal on a Bed of Sauteed Spinach Topped with Proschiutto & Melted Mozzarella in a Marsala Wine Sauce.', 'Veal', 22, 43.95, 2200, 412, 6, 24, 35);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Shrimp Scampi', 'Broiled w/ Garlic Breadcrumbs Served in a Garlic, Clam Juice, Olive Oil & Butter Sauce.', 'Seafood', 22, 42.95, 2150, 480, 6, 32, 38);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Tiramisu', 'Homemade Lady Fingers Soaked in Espresso & Coffee Liquor, Layered w/ Zabaglione Flavored Marscarpone Cheese Covered in Chocolate Shavings.', 'Desserts', 22, 27.95, 1400, 450, 35, 30, 8);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Queso Fundido', 'Melted cheese dip with chorizo and warm tortillas', 'Appetizers', 30, 9.95, 500, 750, 7, 55, 40);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Nachoes Supericos', 'Chips topped with beans, cheese, jalapenos, and guac', 'Appetizers', 30, 12.5, 630, 500, 24, 30, 21);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chicken Fajitas', 'Grilled chicken with onions, peppers, tortillas, and fixings', 'Entrees', 30, 19.95, 1000, 400, 15, 18, 35);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Taco Al Carbon', 'Grilled steak taco with avocado and salsa', 'Tacos', 30, 5.95, 300, 480, 54, 18, 30);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Tex-Mex Burrito', 'Giant burrito with beans, rice, cheese, and choice of protein', 'Entrees', 30, 13.5, 680, 350, 35, 15, 15);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Churros', 'Fried dough sticks rolled in cinnamon sugar with chocolate', 'Desserts', 30, 6, 300, 250, 35, 15, 2);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Guacamole', 'Fresh avocado mashed with lime, onions, and tomatoes', 'Appetizers', 37, 7.95, 400, 150, 7, 12, 3);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Street Corn', 'Grilled corn with cotija, lime mayo, and chili powder', 'Appetizers', 37, 6.75, 340, 240, 22, 16, 7);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Baja Fish Tacos', 'Crispy fish with cabbage, chipotle mayo, and pico de gallo', 'Tacos', 37, 11.5, 580, 350, 15, 15, 23);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Carnitas Bowl', 'Pork carnitas over rice, beans, cheese, and salsa', 'Bowls', 37, 13.95, 700, 575, 46, 21, 35);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Burrito California', 'Stuffed with steak, fries, guac, cheese, and sour cream', 'Entrees', 37, 14.5, 730, 875, 72, 42, 35);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Churro Sundae', 'Churros with vanilla ice cream, chocolate drizzle, and sprinkles', 'Desserts', 37, 7.25, 360, 550, 79, 21, 10);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Roasted Brussel Sprouts', 'Oven roasted, goat cheese, chili honey, almonds.', 'Share + Socialize', 48, 17.95, 900, 135, 11, 10, 6);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Coopers Beach Calamari', 'Crispy fried, lemon garlic aioli, cocktail sauce.', 'Share + Socialize', 48, 20.95, 1050, 90, 3, 2, 16);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Green Goddess', 'Tomato, hard boiled egg, cucumber mesclun greens, grilled lemon.', 'Light + Lively', 48, 19.95, 1000, 500, 10, 10, 10);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Fish & Chips', 'Battered cod, seaside tartare, shoestring french fries.', 'Signatures', 48, 25.95, 1300, 688, 71, 26, 43);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Honey Glazed Salmon', 'Sweet honey-soy glaze, sauteed greens, asparagus, sesame seeds, seafood salad.', 'Signatures', 48, 32.95, 1650, 286, 17, 15, 21);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Thai Beef Jerky', 'Marinated stripped beef in Thai sauce served with spicy sauce.', 'Appetizers', 56, 8, 400, 90, 7, 3, 9);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Shumai', 'Shrimp dumplings fried or steamed served with sesame dipping.', 'Appetizers', 56, 6.5, 330, 58, 3, 4, 4);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Beef Statay', 'Thai-style grilled marinated beef served with peanut sauce and sweet chili sauce.', 'Appetizers', 56, 10, 500, 163, 8, 12, 9);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Miso Soup', 'Soybean broth with tofu, seaweed, and scallions.', 'Soups', 56, 4, 200, 77, 6, 4, 6);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Pad Thai', 'Chicken, pork or beef. With ground peanuts.', 'Noodle and Rice', 56, 13, 650, 613, 52, 35, 23);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Green Salad', 'Fresh garden salad with homemade ginger or peanut dressing.', 'Salads', 56, 4, 200, 200, 27, 8, 10);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Meatballs', 'San marzano tomato sauce, house whipped ricotta, focaccia, calabrian chilis.', 'Starters', 62, 16, 800, 130, 4, 9, 9);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('French Onion Soup', 'Melted swiss & havarti, toasted baguette, chives.', 'Soup & Salads', 62, 11, 550, 371, 39, 16, 17);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Royale With Cheese', 'Allen Brothers double smash patty, American cheese, house sauce, ltop, battered fries.', 'Handhelds', 62, 18, 900, 672, 47, 42, 26);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('NY Strip Steak Frites', 'Allen Brothers certified black angus, famous lentrecote sauce, battered fries.', 'Specialty Cuts', 62, 39, 1950, 1193, 74, 72, 62);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Cajun Chicken', 'Blackened seasoned chicken, gemelli, spicy alfredo, roasted garlic, basil, parmesan confetti, focaccia toast points.', 'Signature Entrées', 62, 23, 1150, 102, 2, 2, 18);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Chongqing Chicken', 'sichuan-style chicken with shishitos and chilis. served with sichuan mayo and wing sauce', 'Dinner - Main Dishes, Noodles & Rice', 67, 24.75, 1240, 280, 13, 17, 18);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Veggie Spring Rolls', '(2 springrolls) served with sesame horseradish aioli', 'Brunch - Duck Duck Favorites', 67, 12.5, 630, 156, 18, 8, 6);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Crab Rangoon', 'served with sweet and sour sauce (2 rangoons)', 'Dinner - Dim Sum', 67, 12.5, 630, 130, 12, 7, 4);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Taiwanese Beef Noodle Soup', 'braised beef, bok choy, chili oil', 'Dinner - Soups', 67, 23, 1150, 222, 22, 8, 16);
insert into ITEMS (NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) VALUES ('Xian Crispy Potatoes', 'xian spice, hot mustard aioli, chili oil', 'Brunch Dishes', 67, 14.5, 730, 356, 48, 17, 10);

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (1, 'Late Delivery', 8.3, 'Loved the dessert!', '2025-04-01 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (1, 'Late Delivery', 6.5, 'Too pricey for the quality.', '2025-04-02 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (5, 'Excellent Experience', 6.0, 'Delivery took longer than expected.', '2025-04-03 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (4, 'Food Quality', 9.2, 'The food arrived hot and fresh.', '2025-04-04 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (1, 'Great Service', 8.9, 'Driver was very polite.', '2025-04-05 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (4, 'Food Quality', 5.4, 'Packaging could be better.', '2025-04-06 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (5, 'Late Delivery', 9.2, 'Too pricey for the quality.', '2025-04-07 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (3, 'Disappointed', 7.5, 'Absolutely loved the meal!', '2025-04-08 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (5, 'Food Quality', 6.2, 'Driver was very polite.', '2025-04-09 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (5, 'Excellent Experience', 9.9, 'Too pricey for the quality.', '2025-04-10 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (5, 'Excellent Experience', 7.1, 'Too pricey for the quality.', '2025-04-11 00:00:00');

INSERT INTO REVIEWS (CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT)
VALUES (5, 'Disappointed', 8.9, 'Packaging could be better.', '2025-04-12 00:00:00');


INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (3, 1, '2025-04-01 00:00:00', 'App crashed during order', 'Customer reached out via app.', 'Closed');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (4, 5, '2025-04-02 00:00:00', 'Driver was rude', 'Customer reached out via app.', 'In Progress');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (10, 2, '2025-04-03 00:00:00', 'Poor packaging', 'Customer reached out via app.', 'In Progress');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (8, 1, '2025-04-04 00:00:00', 'Poor packaging', 'Customer reached out via app.', 'Resolved');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (1, 4, '2025-04-05 00:00:00', 'Points not applied', 'Customer reached out via app.', 'In Progress');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (9, 2, '2025-04-06 00:00:00', 'App crashed during order', 'Customer reached out via app.', 'Resolved');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (2, 1, '2025-04-07 00:00:00', 'Missing item in order', 'Customer reached out via app.', 'Resolved');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (5, 5, '2025-04-08 00:00:00', 'Poor packaging', 'Customer reached out via app.', 'Resolved');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (8, 2, '2025-04-09 00:00:00', 'Delayed delivery', 'Customer reached out via app.', 'Open');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (3, 4, '2025-04-10 00:00:00', 'Driver was rude', 'Customer reached out via app.', 'Closed');

INSERT INTO SUPPORT_TICKETS (ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS)
VALUES (11, 2, '2025-04-11 00:00:00', 'Delayed delivery', 'Customer reached out via app.', 'Resolved');


insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (1, 'Suzuki', 'Grand Vitara', 'Turquoise');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (2, 'Chevrolet', 'Astro', 'Turquoise');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (3, 'Dodge', 'Ram Wagon B150', 'Fuscia');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (6, 'Ford', 'E150', 'Violet');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (7, 'Mercedes-Benz', 'M-Class', 'Orange');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (8, 'Dodge', 'Caravan', 'Blue');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (11, 'Cadillac', 'DeVille', 'Yellow');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (12, 'Land Rover', 'Range Rover', 'Purple');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (13, 'Mercedes-Benz', 'E-Class', 'Yellow');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (16, 'Maybach', '57', 'Pink');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (17, 'Lexus', 'SC', 'Green');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (18, 'Chevrolet', 'Sportvan G20', 'Khaki');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (21, 'GMC', 'Sierra 2500', 'Pink');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (22, 'MINI', 'Cooper', 'Teal');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (23, 'Ford', 'Bronco II', 'Indigo');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (26, 'GMC', 'Sonoma', 'Indigo');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (27, 'Lexus', 'IS', 'Turquoise');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (28, 'Dodge', 'Spirit', 'Teal');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (31, 'MINI', 'Cooper Clubman', 'Aquamarine');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (32, 'Chrysler', 'Sebring', 'Fuscia');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (33, 'Volvo', 'C70', 'Maroon');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (36, 'Dodge', 'Dakota', 'Fuscia');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (37, 'GMC', 'Yukon', 'Purple');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (38, 'Chevrolet', 'Silverado 2500', 'Aquamarine');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (41, 'Pontiac', 'GTO', 'Purple');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (42, 'Nissan', 'GT-R', 'Turquoise');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (43, 'Hummer', 'H1', 'Teal');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (46, 'Saab', '9000', 'Crimson');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (47, 'Volvo', 'V70', 'Orange');
insert into VEHICLES (OWNER_ID, MAKE, MODEL, COLOR) values (48, 'Dodge', 'Magnum', 'Mauv');


INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (10, 2, 2, 10.99, 'Extra napkins');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (4, 14, 1, 8.99, 'No preferences');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (3, 13, 2, 11.50, 'Well done');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (4, 3, 4, 7.50, 'No sauce');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (7, 15, 3, 8.25, 'Double portion');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (7, 2, 2, 10.99, 'Well done');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (9, 15, 3, 8.25, 'No sauce');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (9, 6, 3, 12.50, 'Extra spicy');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (1, 6, 2, 12.50, 'Extra spicy');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (9, 12, 2, 9.99, 'No salt');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (1, 5, 3, 6.99, 'Extra napkins');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (2, 8, 5, 11.25, '');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (9, 2, 1, 10.99, 'No sauce');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (10, 10, 4, 7.50, 'On the side');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (6, 5, 4, 6.99, 'No onions');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (9, 13, 2, 11.50, 'Well done');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (6, 11, 1, 10.75, 'No salt');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (10, 14, 5, 8.99, 'Well done');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS)
VALUES (6, 13, 4, 11.50, 'Extra napkins');



-- Execute update statements
-- (Copy contents of Updates.txt here)
-- Execute update statements
INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (101, '1972-03-23', 'Bertram', 'Beard', 'bertbeard1@gmail.com', '(929) 382-2739', '774 Mammoth St., Brooklyn, NY 11225', 68, '2020-01-30');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (102, '1972-05-07', 'Zachary', 'Cherry', 'zcherry@gmail.com', '(469) 768-1890', '3421 Sardis Sta, Dallas, TX 75207', 3541, '2020-08-05');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (103, '1974-09-06', 'Myra', 'Bishop', 'myrab@yahoo.com', '(773) 051-0712', '648 Cherry Camp Road, Chicago, IL 60631', 4187, '2020-08-21');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (104, '1991-08-09', 'Dudley', 'Payne', 'payne46@outlook.com', '(332) 685-2096', '7999 Lake Forest Rd., New York, NY 10024', 3588, '2020-09-04');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (105, '1991-11-16', 'Amelia', 'Shepard', 'ashepard@outlook.com', '(771) 914-7549', '1301 K Street NW, Washington, D.C. 20001', 1778, '2021-10-24');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (106, '1993-01-16', 'Moses', 'Graham', 'mosesgraham@gmail.com', '(718) 237-4188', '9079 Sulphur Springs St., Staten Island, NY 10306', 4006, '2022-01-23');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (107, '1996-11-15', 'Constance', 'Barrett', 'cbarrett22@outlook.com', '(832) 411-7497', '4964 Brooke Street, Houston, TX 77025', 1727, '2022-05-06');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (108, '1999-08-19', 'Stanton', 'Watts', 'stanwatts@yahoo.com', '(771) 861-2802', '1301 K Street NW, Washington, D.C. 20001', 3345, '2022-05-09');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (109, '2004-01-21', 'Ronald', 'Villarreal', 'villarreal@gmail.com', '(347) 771-9046', '916 Wentworth Dr., Brooklyn, NY 11215', 4452, '2022-08-18');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS, REWARD_POINTS, JOIN_DATE)
VALUES (110, '2004-05-30', 'Jeannine', 'Dawson', 'jeannined@gmail.com', '(813) 504-5778', '1 Tampa General Circle, Tampa, FL, 33606', 361, '2023-06-02');

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES (1, 'New York', 'NY', 8258000, 1.05);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES (2, 'Washington', 'DC', 678972, 1.06);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES (3, 'Tampa', 'FL', 404364, 1.07);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES (4, 'Chicago', 'IL', 2664000, 1.10);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES (5, 'Dallas', 'TX', 1303000, 1.08);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES (6, 'Denver', 'CO', 716577, 1.05);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES(7, 'Las Vegas', 'NV', 606929, 1.08);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES(8, 'Los Angeles', 'CA', 3821000, 1.10);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES(9, 'San Francisco', 'CA', 808988, 1.09);

INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES(10, 'Seattle', 'WA', 755078, 1.10);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (1, 'Vics Pizzeria', 'Italian', '2020-04-17', '275 Mulberry St, New York, NY 10012', 1);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (2, 'Uber Burger', 'American', '2020-05-30', '1250 9th St NW, Washington, DC 20001', 2);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (3, 'Masala Kitchen', 'Indian', '2020-12-17', '1701 E 8th Ave, Tampa, FL 33605', 3);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (4, 'Cafe Orchid', 'Thai', '2021-05-17', '1546 W Chicago Ave, Chicago, IL 60642', 4);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (5, 'Casa Roja', 'Mexican', '2021-10-07', '3011 Gulden Ln #108, Dallas, TX 75212', 5);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (6, 'Sakura', 'Japanese', '2021-10-30', '2701 W Dallas St, Houston, TX 77019', 6);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (7, 'Ho Wok', 'Chinese', '2022-07-10', '2917 W Mississippi Ave, Denver, CO 80219', 7);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (8, 'McDonalds', 'American', '2023-08-20', '2810 S Figueroa St, Los Angeles, CA 90007', 8);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (9, 'Little Original Joes', 'Italian', '2023-12-06', '2301 Chestnut Street, San Francisco, California 94123', 9);

INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, JOIN_DATE, ADDRESS, MARKET_ID)
VALUES (10, 'UmmaDak', 'Korean', '2024-12-24', '512 S King St, Seattle, WA 98104', 10);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (201, 'John', 'Smith', 'Customer Support Agent', 1, 'John.Smith@eatstoyou.com', '555-123-4567', '2022-06-15', 9500.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (202, 'Jane', 'Doe', 'Customer Support Agent', 2, 'Jane.Doe@eatstoyou.com', '555-234-5678', '2021-03-10', 1100.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (203, 'Emily', 'Davis', 'Customer Support Agent', 3, 'Emily.Davis@eatstoyou.com', '555-345-6789', '2023-01-08', 1250.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (204, 'Michael', 'Brown', 'Customer Support Agent', 4, 'Michael.Brown@eatstoyou.com', '555-456-7890', '2020-11-03', 7500.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (205, 'Sarah', 'Wilson', 'Customer Support Agent', 5, 'Sarah.Wilson@eatstoyou.com', '555-567-8901', '2020-04-22', 8500.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (206, 'Robert', 'Johnson', 'Customer Support Agent', 6, 'Robert.Johnson@eatstoyou.com', '555-678-9012', '2022-09-12', 9700.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (207, 'Jessica', 'Lee', 'Customer Support Agent', 7, 'Jessica.Lee@eatstoyou.com', '555-789-0123', '2020-07-19', 7200.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (208, 'David', 'Garcia', 'Customer Support Agent', 8, 'David.Garcia@eatstoyou.com', '555-890-1234', '2023-02-15', 6500.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (209, 'Olivia', 'Martinez', 'Customer Support Agent', 9, 'Olivia.Martinez@eatstoyou.com', '555-901-2345', '2021-12-01', 8800.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (210, 'Ethan', 'Moore', 'Customer Support Agent', 10, 'Ethan.Moore@eatstoyou.com', '555-012-3456', '2020-05-10', 9300.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (301, 'Chloe', 'Evans', 'Delivery Driver', 1, 'Chloe.Evans@eatstoyou.com', '555-321-4321', '2021-08-21', 1020.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (302, 'Daniel', 'White', 'Delivery Driver', 2, 'Daniel.White@eatstoyou.com', '555-432-5432', '2020-10-14', 9500.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (303, 'Emma', 'Hall', 'Delivery Driver', 3, 'Emma.Hall@eatstoyou.com', '555-543-6543', '2020-09-21', 8700.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (304, 'James', 'Wright', 'Delivery Driver', 4, 'James.Wright@eatstoyou.com', '555-654-7654', '2022-12-05', 1250.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (305, 'Lily', 'King', 'Delivery Driver', 5, 'Lily.King@eatstoyou.com', '555-765-8765', '2020-06-30', 1150.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (306, 'Andrew', 'Lopez', 'Delivery Driver', 6, 'Andrew.Lopez@eatstoyou.com', '555-876-9876', '2021-02-11', 9200.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (307, 'Ava', 'Clark', 'Delivery Driver', 7, 'Ava.Clark@eatstoyou.com', '555-987-0987', '2020-03-28', 8000.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (308, 'William', 'Baker', 'Delivery Driver', 8, 'William.Baker@eatstoyou.com', '555-098-1098', '2020-08-16', 9000.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (309, 'Mia', 'Adams', 'Delivery Driver', 9, 'Mia.Adams@eatstoyou.com', '555-876-5432', '2021-07-07', 9400.00);

INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, START_DATE, SALARY) 
VALUES (310, 'Noah', 'Carter', 'Delivery Driver', 10, 'Noah.Carter@eatstoyou.com', '555-432-6789', '2022-04-18', 8500.00);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (401, 101, 'Credit Card', 'American Express', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (402, 101, 'Credit Card', 'Visa', FALSE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (403, 102, 'Checking Account', 'Chase', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (404, 103, 'Checking Account', 'Bank of America', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (405, 104, 'Credit Card', 'MasterCard', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (406, 105, 'Debit Card', 'Wells Fargo', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (407, 106, 'Credit Card', 'American Express', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (408, 107, 'Checking Account', 'Chase', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (409, 108, 'Credit Card', 'Visa', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (410, 109, 'Checking Account', 'Wells Fargo', TRUE);

INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (411, 110, 'Credit Card', 'MasterCard', TRUE);

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1001, 101, 1, 201, 401, 0, '2024-03-10 14:17:23', '2024-03-10 14:41:42');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1002, 104, 1, 201, 405, 1025, '2024-03-11 18:33:11', '2024-03-11 19:04:38');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1003, 108, 2, 202, 409, 1046, '2024-03-12 12:46:37', '2024-03-12 13:15:20');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1004, 108, 2, 202, 409, 487, '2024-03-13 19:20:15', '2024-03-13 19:38:31');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1005, 102, 5, 205, 403, 869, '2024-03-14 17:37:46', '2024-03-14 18:10:57');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1006, 110, 3, 203, 411, 866, '2024-03-15 13:52:33', '2024-03-15 14:19:47');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1007, 109, 1, 201, 410, 893, '2024-03-16 20:08:34', '2024-03-16 20:41:33');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1008, 106, 1, 201, 407, 121, '2024-03-17 16:24:02', '2024-03-17 16:50:45');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1009, 103, 4, 204, 404, 887, '2024-03-18 11:17:08', '2024-03-18 11:40:39');

INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED, TIME_PLACED, TIME_RECEIVED)
VALUES (1010, 107, 6, 206, 406, 1416, '2024-03-19 19:34:04', '2024-03-19 20:10:40');

--Populate ITEMS table
INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (1, 'Margherita Pizza', 'Classic pizza with tomato sauce, mozzarella, and basil', 'Pizza', 1, 12.99, 130, 850, 95, 24, 36);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (2, 'Cheeseburger', 'Beef patty with cheddar cheese, lettuce, tomato, and special sauce', 'Burgers', 2, 9.99, 100, 750, 45, 38, 32);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (3, 'Caesar Salad', 'Romaine lettuce, croutons, parmesan cheese, and Caesar dressing', 'Salads', 1, 8.50, 85, 320, 15, 22, 12);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (4, 'Chicken Tikka Masala', 'Grilled chicken in creamy tomato sauce with Indian spices', 'Indian', 3, 14.99, 150, 580, 32, 24, 42);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (5, 'Chocolate Brownie', 'Rich chocolate brownie with walnuts', 'Desserts', 2, 5.99, 60, 420, 52, 24, 6);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (6, 'Pad Thai', 'Rice noodles with tofu, bean sprouts, peanuts, and tamarind sauce', 'Thai', 4, 11.50, 115, 620, 88, 18, 22);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (7, 'Beef Burrito', 'Flour tortilla filled with beef, rice, beans, cheese, and salsa', 'Mexican', 5, 10.99, 110, 750, 82, 28, 34);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (8, 'Veggie Sushi Roll', 'Sushi roll with cucumber, avocado, and carrot', 'Japanese', 6, 8.99, 90, 380, 68, 8, 10);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (9, 'Garlic Bread', 'Toasted bread with garlic butter and herbs', 'Sides', 1, 4.99, 50, 340, 42, 18, 8);

INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN) 
VALUES (10, 'Tiramisu', 'Italian dessert with coffee-soaked ladyfingers and mascarpone cream', 'Desserts', 3, 7.50, 75, 450, 46, 28, 8);

--Populate REVIEWS table 
INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (1, 101, 'Amazing food!', 8.0, 'The pizza was absolutely delicious. Will order again!', '2024-03-10 14:23:45');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (2, 102, 'Disappointing delivery', 3.0, 'Food was cold when it arrived', '2024-03-11 18:45:12');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (3, 103, 'Great service', 8.0, 'Food was delivered earlier than expected', '2024-03-12 20:10:33');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (4, 104, 'Decent quality', 6.5, 'The burger was good but not exceptional', '2024-03-12 13:25:50');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (5, 105, 'Outstanding!', 9.0, 'Best Thai food I have ever had', '2024-03-13 19:34:21');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (6, 106, 'Not worth the price', 4.0, 'Portion sizes were smaller than expected for the price', '2024-03-14 12:45:36');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (7, 107, 'Delicious dessert', 8.0, 'The tiramisu was heavenly', '2024-03-14 21:15:48');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (8, 108, 'Missing items', 2.5, 'My order was incomplete and customer service was unhelpful', '2024-03-15 17:30:22');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (9, 109, 'Excellent variety', 8.5, 'I love the wide selection of dishes available', '2024-03-16 14:55:10');

INSERT INTO REVIEWS (REVIEW_ID, CUSTOMER_ID, SUBJECT, RATING, COMMENTS, DATE_LEFT) 
VALUES (10, 110, 'Fresh ingredients', 7.5, 'You can really taste the quality of the ingredients', '2024-03-17 11:20:45');

--Populate SUPPORT_TICKETS table 
INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (1, 1001, 201, '2024-03-10 15:30:20', 'Wrong order delivered', 'Customer received chicken instead of beef burrito', 'Closed');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (2, 1002, 202, '2024-03-11 19:10:45', 'Missing items', 'Garlic bread was not included in the delivery', 'In Progress');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (3, 1003, 203, '2024-03-12 13:45:30', 'Late delivery', 'Order was delivered 45 minutes after the estimated time', 'Open');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (4, 1004, 204, '2024-03-13 18:20:15', 'Cold food', 'Pizza was cold upon arrival', 'Closed');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (5, 1005, 205, '2024-03-14 12:15:50', 'Overcharged', 'Customer was charged for items not ordered', 'In Progress');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (6, 1006, 206, '2024-03-15 14:40:25', 'Quality issue', 'Food did not meet expected quality standards', 'Open');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (7, 1007, 207, '2024-03-16 20:30:10', 'Delivery to wrong address', 'Order was delivered to neighbor', 'Closed');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (8, 1008, 208, '2024-03-17 17:50:35', 'Incorrect payment', 'Loyalty points were not applied', 'Open');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (9, 1009, 209, '2024-03-18 11:25:40', 'Damaged packaging', 'Food was spilled due to damaged packaging', 'In Progress');

INSERT INTO SUPPORT_TICKETS (TICKET_ID, ORDER_ID, AGENT_ID, DATE_OPENED, COMPLAINT, COMMENTS, STATUS) 
VALUES (10, 1010, 210, '2024-03-19 13:15:55', 'Rude delivery person', 'Driver was unprofessional during delivery', 'Open');

--Populate VEHICLES table 
INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (1, 301, 'Car', 'Toyota Corolla', 'White');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (2, 302, 'Motorcycle', 'Honda CBR', 'Red');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (3, 303, 'Bicycle', 'Trek FX', 'Black');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (4, 304, 'Car', 'Honda Civic', 'Blue');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (5, 305, 'Scooter', 'Vespa Primavera', 'Green');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (6, 306, 'Car', 'Ford Focus', 'Silver');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (7, 307, 'Motorcycle', 'Yamaha YZF', 'Black');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (8, 308, 'Bicycle', 'Specialized Sirrus', 'Red');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (9, 309, 'Car', 'Nissan Sentra', 'Gray');

INSERT INTO VEHICLES (VEHICLE_ID, OWNER_ID, TYPE, MODEL, COLOR) 
VALUES (10, 310, 'Scooter', 'Piaggio Liberty', 'Yellow');

--Populate ORDERED_ITEMS table 
INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1001, 1, 2, 12.99, 'Extra cheese', '2024-03-10 14:15:30');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1002, 3, 1, 8.50, 'Dressing on the side', '2024-03-11 18:30:45');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1003, 5, 3, 5.99, 'No nuts', '2024-03-12 12:45:20');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1004, 2, 1, 9.99, 'No tomatoes', '2024-03-13 19:20:15');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1005, 7, 2, 10.99, 'Extra spicy', '2024-03-14 17:35:50');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1006, 4, 1, 14.99, 'Mild spice level', '2024-03-15 13:50:25');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1007, 9, 2, 4.99, 'Extra garlic', '2024-03-16 20:05:10');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1008, 10, 1, 7.50, 'No alcohol', '2024-03-17 16:20:35');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1009, 6, 1, 11.50, 'No peanuts', '2024-03-18 11:15:40');

INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, SPECIAL_REQUESTS, ADDED_AT) 
VALUES (1010, 8, 3, 8.99, 'Extra wasabi', '2024-03-19 19:30:55');


-- Run constraint violation checks
-- (Copy contents of ConstraintsCheck.txt here)

-- Constraints
-- 1. Violating UNIQUE constraint on EMAIL

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS)
VALUES (1, '1990-01-01', 'John', 'Doe', 'john@gmail.com', '123-456-7890', '123 Main St');

INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS)
VALUES (2, '2000-02-02', 'Jane', 'Smith', 'john@gmail.com', '987-654-3210', '456 Oak Ave');

-- 2. Violating CHECK constraint on REWARD_POINTS
UPDATE CUSTOMERS
SET REWARD_POINTS = -50
WHERE CUSTOMER_ID = 1;
-- Default value takes over and resets award points to 0
 
-- 3. MARKETS Table Violations
 
-- Violating CHECK constraint on SALES_TAX
INSERT INTO MARKETS (MARKET_ID, NAME, STATE, POPULATION, SALES_TAX)
VALUES (1, 'Downtown', 'CA', 500000, 2.5);

-- 4. RESTAURANTS Table Violations
 
-- Violating FOREIGN KEY constraint on MARKET_ID
INSERT INTO RESTAURANTS (RESTAURANT_ID, NAME, CUISINE, ADDRESS, MARKET_ID)
VALUES (1, 'Pizza Palace', 'Italian', '789 Pine St', 999);
 
-- 5. EMPLOYEES Table Violations
 
-- Violating UNIQUE constraint on EMAIL
INSERT INTO EMPLOYEES (EMPLOYEE_ID, FIRST_NAME, LAST_NAME, ROLE, MARKET_ID, EMAIL, PHONE, SALARY)
VALUES (1, 'Bob', 'Johnson', 'Driver', 1, 'bob@example.com', '555-123-4567', 45000);

 
--6. Payments violation
INSERT INTO PAYMENTS (PAYMENT_ID, OWNER_ID, TYPE, PROVIDER, IS_DEFAULT)
VALUES (1, 999, 'Credit Card', 'Visa', TRUE);
 
--7. Violating Check constraint on points_applied
INSERT INTO ORDERS (ORDER_ID, CUSTOMER_ID, RESTAURANT_ID, DRIVER_ID, PAYMENT_ID, POINTS_APPLIED)
VALUES (2, 1, 1, 1, 1, -100);

-- 8. Violating NOT NULL constraint on LAST_NAME in CUSTOMERS
INSERT INTO CUSTOMERS (CUSTOMER_ID, DOB, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS)
VALUES (4, '1992-05-05', 'Emily', NULL, 'emily@example.com', '555-678-1234', '101 Maple St');

--9. Violating NOT NULL constraint by updating EMPLOYEES PHONE to NULL
UPDATE EMPLOYEES
SET PHONE = NULL
WHERE EMPLOYEE_ID = 1;

--10. Insert an item with negative CALORIES (violates CHECK constraint on CALORIES)
INSERT INTO ITEMS (ITEM_ID, NAME, DESCRIPTION, CATEGORY, RESTAURANT_ID, PRICE, POINTS_WORTH, CALORIES, CARBOHYDRATES, FAT, PROTEIN)
VALUES (2, 'Salad', 'Fresh garden salad', 'Healthy', 1, 5.99, 5, -100, 10, 2, 3);

--11. Insert into ORDERED_ITEMS with a non-existent ITEM_ID (violates FOREIGN KEY constraint)
INSERT INTO ORDERED_ITEMS (ORDER_ID, ITEM_ID, QUANTITY, PRICE_AT_ORDER, ADDED_AT)
VALUES (1, 999, 1, 5.99, CURRENT_TIMESTAMP);



