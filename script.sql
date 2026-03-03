

------------------------------------------------------------------------

drop table if exists tbl1

CREATE TABLE tbl1
(
	UserID UInt64,
	PageViews UInt8,
	Duration UInt8,
	Sign Int8,
	Version UInt8
)
ENGINE = VersionedCollapsingMergeTree(Sign, Version)
ORDER BY UserID;

INSERT INTO tbl1 (UserID, PageViews, Duration, Sign, Version) VALUES (4324182021466249494, 5, 146, -1, 1);

INSERT INTO tbl1 (UserID, PageViews, Duration, Sign, Version) VALUES (4324182021466249494, 5, 146, 1, 1), (4324182021466249494, 6, 185, 1, 2);


SELECT * FROM tbl1;

--4324182021466249494	5	146	-1	1
--4324182021466249494	5	146	1	1
--4324182021466249494	6	185	1	2


SELECT * FROM tbl1 final;

--4324182021466249494	6	185	1	2




------------------------


CREATE TABLE tbl2
(
	key UInt32,
	value UInt32
)
ENGINE = SummingMergeTree(value)
ORDER BY key;

INSERT INTO tbl2 Values(1,1),(1,2),(2,1);

select * from tbl2;

--1	3
--2	1




------------------------


drop table if exists tbl3

CREATE TABLE tbl3
(
	`id` Int32,
	`status` String,
	`price` String,
	`comment` String
)
ENGINE = ReplacingMergeTree()
PRIMARY KEY (id)
ORDER BY (id, status);

INSERT INTO tbl3 VALUES (23, 'success', '1000', 'Confirmed');
INSERT INTO tbl3 VALUES (23, 'success', '2000', 'Cancelled');



SELECT * from tbl3 WHERE id=23;

--23	success	1000	Confirmed
--23	success	2000	Cancelled

SELECT * from tbl3 FINAL WHERE id=23;


------------------------

drop table if exists tbl4

CREATE TABLE tbl4
(
	CounterID UInt8,
	StartDate Date,
	UserID UInt64
) ENGINE = MergeTree() --ReplacingMergeTree(StartDate)
PARTITION BY toYYYYMM(StartDate)
ORDER BY (CounterID, StartDate);

INSERT INTO tbl4 VALUES(0, '2019-11-11', 1);
INSERT INTO tbl4 VALUES(1, '2019-11-12', 1);


drop table if exists tbl5

CREATE TABLE tbl5
(
	CounterID UInt8,
	StartDate Date,
	UserID AggregateFunction(uniq, UInt64)
) ENGINE = AggregatingMergeTree()
PARTITION BY toYYYYMM(StartDate)
ORDER BY (CounterID, StartDate);


INSERT INTO tbl5
select CounterID, StartDate, uniqState(UserID)
from tbl4
group by CounterID, StartDate;


INSERT INTO tbl5 VALUES (1,'2019-11-12',1);


--SQL Error [22000]: Code: 53. DB::Exception: Cannot convert UInt64 to AggregateFunction(uniq, UInt64):
--While executing ValuesBlockInputFormat. (TYPE_MISMATCH)


SELECT uniqMerge(UserID) AS state
FROM tbl5
GROUP BY CounterID, StartDate;


--1
--1

------------------------


CREATE TABLE tbl6
(
	`id` Int32,
	`status` String,
	`price` String,
	`comment` String,
	`sign` Int8
)
ENGINE = CollapsingMergeTree(sign)
PRIMARY KEY (id)
ORDER BY (id, status);

INSERT INTO tbl6 VALUES (23, 'success', '1000', 'Confirmed', 1);
INSERT INTO tbl6 VALUES (23, 'success', '1000', 'Confirmed', -1), (23, 'success', '2000', 'Cancelled', 1);


SELECT * FROM tbl6;

--23	success	1000	Confirmed	1
--23	success	1000	Confirmed	-1
--23	success	2000	Cancelled	1

SELECT * FROM tbl6 FINAL;


--23	success	2000	Cancelled	1


