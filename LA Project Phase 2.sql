-- Run first
IF DB_ID (N'LMS') IS NOT NULL
DROP DATABASE LMS;
GO
 
-- Run Second
CREATE DATABASE LMS
ON PRIMARY (
NAME = LMS_dat,
FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\LMS.mdf', size = 10, maxsize = 50, filegrowth = 5)
log ON
(
NAME = LMS_log,
FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\LMS.ldf', size = 10, maxsize = 50, filegrowth = 5
)
GO

-- Run Last
USE LMS
GO

DROP TABLE IF EXISTS Instructor
GO
CREATE TABLE Instructor (
	InstructorID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	-------------------------------------
	firstName VARCHAR(50) NOT NULL,
	lastName VARCHAR(50) NOT NULL,
	phoneNum VARCHAR(10) NOT NULL,
	email VARCHAR(255) NOT NULL,
	[language] VARCHAR(50) NOT NULL,
	[description] VARCHAR(255) NULL,
	profile_Picture VARCHAR(255) NULL,


	CONSTRAINT primKeyInstructorID PRIMARY KEY (InstructorID),
	CONSTRAINT Chk_InstructorEmailAddress CHECK (email LIKE '%@%.%'),
	CONSTRAINT chk_ValidInstructorPhoneNum CHECK (phoneNum LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
	CONSTRAINT Chk_InstructorPictureFileType CHECK (profile_Picture LIKE '%.png' OR profile_Picture LIKE '%.jpeg'),
);

DROP TABLE IF EXISTS Class
GO
CREATE TABLE Class (
	ClassID INT IDENTITY(1, 1) NOT NULL,
	InstructorID INT NOT NULL,
	-------------------------------------


	CONSTRAINT primKeyClassID PRIMARY KEY (ClassID),
	CONSTRAINT forgKeyInstructorID FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID),
	CONSTRAINT UniqueStudent UNIQUE (ClassID, InstructorID),
);

DROP TABLE IF EXISTS Student
GO
CREATE TABLE Student (
	StudentID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	-------------------------------------
	firstName VARCHAR(50) NOT NULL,
	lastName VARCHAR(50) NOT NULL,
	phoneNum VARCHAR(10) NOT NULL,
	email VARCHAR(255) NOT NULL,
	[language] VARCHAR(50) NOT NULL,
	[description] VARCHAR(255) NULL,
	profile_Picture VARCHAR(255) NULL


	CONSTRAINT primKeyStudentID PRIMARY KEY (StudentID),
	CONSTRAINT Chk_StudentEmailAddress CHECK (email LIKE '%@%.%'),
	CONSTRAINT chk_ValidStudentPhoneNum CHECK (phoneNum LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
	CONSTRAINT Chk_StudentPictureFileType CHECK (profile_Picture LIKE '%.png' OR profile_Picture LIKE '%.jpeg')
);

DROP TABLE IF EXISTS ClassStudents
GO
CREATE TABLE ClassStudents (
	ClassID INT NOT NULL,
	StudentID INT NOT NULL,
	-------------------------------------
	StudentGrade DECIMAL(3, 1) NOT NULL,
	Enrollment_Date DATE NOT NULL,
	Currently_Enrolled INT NOT NULL


	CONSTRAINT primKeyClassStudents PRIMARY KEY (ClassID, StudentID),
	CONSTRAINT UniqueStudents UNIQUE (ClassID, StudentID)
);

DROP TABLE IF EXISTS [Student Inbox]
GO
CREATE TABLE [Student Inbox] (
	InboxNum INT IDENTITY(1, 1) NOT NULL UNIQUE,
	StudentID INT NOT NULL,
	-------------------------------------
	fromPerson VARCHAR(50) NOT NULL,
	[name] VARCHAR(100) NOT NULL,
	[text] VARCHAR(255) NOT NULL,
	posted_Datetime DATETIME NOT NULL


	CONSTRAINT primKeyInboxID PRIMARY KEY (InboxNum),
	CONSTRAINT forgKeyStudentID FOREIGN KEY (StudentID) REFERENCES Student(StudentID)
);

DROP TABLE IF EXISTS Section
GO
CREATE TABLE Section (
	SectionID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	ClassID INT NOT NULL,
	-------------------------------------
	posted INT NOT NULL,
	created_Datetime DATETIME NOT NULL


	CONSTRAINT primKeySectionID PRIMARY KEY (SectionID),
	CONSTRAINT forgKeySectionClassID FOREIGN KEY (ClassID) REFERENCES Class(ClassID)
);

DROP TABLE IF EXISTS Files
GO
CREATE TABLE Files (
	FileID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	-------------------------------------
	[name] VARCHAR(100) NOT NULL,
	uploadedOn DATETIME NOT NULL,
	[file] VARCHAR(255) NOT NULL


	CONSTRAINT primKeyFileID PRIMARY KEY (FileID)
);

DROP TABLE IF EXISTS [Section Files]
GO
CREATE TABLE [Section Files] (
	SectionID INT NOT NULL,
	FileID INT NOT NULL,
	-------------------------------------
	posted INT NOT NULL

	
	CONSTRAINT primKeySectionFiles PRIMARY KEY (SectionID, FileID)
);

DROP TABLE IF EXISTS Assignment
GO
CREATE TABLE Assignment (
	AssignmentID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	-------------------------------------
	scored_Points INT NOT NULL,
	points INT NOT NULL DEFAULT -1,
	start_Datetime DATETIME NOT NULL,
	due_Datetime DATETIME NOT NULL,
	attemptsNum INT NOT NULL,
	missing CHAR NOT NULL,
	assignment_Description VARCHAR(255) NOT NULL,
	comment VARCHAR(255) NULL,
	assignmentFile VARCHAR(255) NOT NULL,
	submissionFile VARCHAR(255) NOT NULL,


	CONSTRAINT primKeyAssignmentID PRIMARY KEY (AssignmentID)
);

DROP TABLE IF EXISTS [Section Assignments]
GO
CREATE TABLE [Section Assignments] (
	SectionID INT NOT NULL,
	AssignmentID INT NOT NULL,
	-------------------------------------
	posted INT NOT NULL,
	addedOn DATETIME NOT NULL


	CONSTRAINT primKeySectionAssignments PRIMARY KEY (SectionID, AssignmentID)
);

DROP TABLE IF EXISTS Quiz
GO
CREATE TABLE Quiz (
	QuizID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	-------------------------------------
	[name] VARCHAR(100) NOT NULL,
	total_Points INT NOT NULL,
	published_Date DATETIME NOT NULL,
	dueDate DATETIME NOT NULL,
	numQuestions INT NOT NULL,
	timeLimit TIME NOT NULL,
	instructions VARCHAR(255) NOT NULL,
	attemptsNum INT NOT NULL,
	scored_Points INT NOT NULL DEFAULT -1,
	questionsFile VARCHAR(255) NOT NULL


	CONSTRAINT primKeyQuizID PRIMARY KEY (QuizID),
	CONSTRAINT chkQuestionsFile CHECK (questionsFile LIKE '%.json')
);

DROP TABLE IF EXISTS [Section Quizes]
GO
CREATE TABLE [Section Quizes] (
	SectionID INT NOT NULL,
	QuizID INT NOT NULL,
	-------------------------------------
	posted INT NOT NULL


	CONSTRAINT primKeySectionQuizes PRIMARY KEY (SectionID, QuizID)
);

DROP TABLE IF EXISTS Announcments
GO
CREATE TABLE Announcments (
	AnnouncmentsID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	ClassID INT NOT NULL,
	-------------------------------------
	[name] VARCHAR(100) NOT NULL,
	publisher_Name VARCHAR(100) NOT NULL,
	[text] VARCHAR(255) NOT NULL,
	posted_Datetime DATETIME NOT NULL,
	image_File VARCHAR(255) NOT NULL


	CONSTRAINT primKeyAnnouncmentsID PRIMARY KEY (AnnouncmentsID),
	CONSTRAINT forgKeyAnnouncmentsClassID FOREIGN KEY (ClassID) REFERENCES Class(ClassID),
	CONSTRAINT Chk_AnnounPictureFileType CHECK (image_File LIKE '%.png' OR image_File LIKE '%.jpeg')
);

DROP TABLE IF EXISTS Discussion
GO
CREATE TABLE Discussion (
	DiscussionID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	ClassID INT NOT NULL,
	-------------------------------------
	[name] VARCHAR(100) NOT NULL,
	[text] VARCHAR(255) NOT NULL,
	repliesNum INT NOT NULL,
	points INT NOT NULL DEFAULT -1,
	due_Datetime DATETIME NOT NULL


	CONSTRAINT primKeyDiscussionID PRIMARY KEY (DiscussionID),
	CONSTRAINT forgKeyDiscussionClassID FOREIGN KEY (ClassID) REFERENCES Class(ClassID),
);

DROP TABLE IF EXISTS Post
GO
CREATE TABLE Post (
	PostID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	DiscussionID INT NOT NULL,
	-------------------------------------
	[name] VARCHAR(100) NOT NULL,
	person VARCHAR(100) NOT NULL,
	[text] VARCHAR(255) NOT NULL,
	posted_Datetime DATETIME NOT NULL


	CONSTRAINT primKeyPostID PRIMARY KEY (PostID)
	CONSTRAINT forgKeyDiscussionID FOREIGN KEY (DiscussionID) REFERENCES Discussion(DiscussionID)
);

DROP TABLE IF EXISTS Reply
GO
CREATE TABLE Reply (
	ReplyID INT IDENTITY(1, 1) NOT NULL UNIQUE,
	PostID INT NOT NULL,
	-------------------------------------
	[name] VARCHAR(100) NOT NULL,
	person VARCHAR(100) NOT NULL,
	[text] VARCHAR(255) NOT NULL,
	posted_Datetime DATETIME NOT NULL


	CONSTRAINT primKeyReplyID PRIMARY KEY (ReplyID)
	CONSTRAINT forgKeyPostID FOREIGN KEY (PostID) REFERENCES Post(PostID)
);

-- Insert instructors data
INSERT INTO Instructor (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Alcaeus', 'Endre', '3636523005', 'kidehen@live.com', 'English', NULL, NULL);
INSERT INTO Instructor (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Isidor', 'Jakov', '9334621514', 'telbij@aol.com', 'French', NULL, NULL);
INSERT INTO Instructor (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Flora', 'Zuhra', '8205208679', 'jigsaw@me.com', 'Spanish', NULL, NULL);
INSERT INTO Instructor (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Branimira', 'Eider', '2018515881', 'poloprince@nicnic.pro', 'German', NULL, NULL);
INSERT INTO Instructor (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Wisdom', 'Vidar', '2011313407', 'kxbz5m5z@clonetrust.com', 'Dutch', NULL, NULL);
INSERT INTO Instructor (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Aeron', 'Natalio', '2011888591', 'muldrowdarius80@bosakun.com', 'Spanish', NULL, NULL);

-- Add students data
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Nkiruka', 'Flanagan', '3297754773', 'parrt@msn.com', 'German', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Rozalija', 'Nanuq', '7103671795', 'warrior@yahoo.ca', 'Spanish', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Robert', 'Edan', '6039469481', 'hermes@verizon.net', 'English', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Payne', 'Jaskólski', '4859498593', 'zeitlin@att.net', 'English', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Marja', 'Althea', '7669133938', 'kudra@optonline.net', 'French', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Flaminia', 'Schulz', '4529746526', 'ubergeeb@verizon.net', 'French', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Haley ', 'Muller', '8138403043', 'jgmyers@msn.com', 'English', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Zhulong', 'Rigby', '5063746957', 'chlim@msn.com', 'German', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Mathilda', 'Böhler', '7713940104', 'ebassi@outlook.com', 'German', NULL, NULL);
INSERT INTO Student (firstName, lastName, phoneNum, email, [language], [description], profile_Picture) 
	VALUES ('Ronald', 'Griffith', '8034186831', 'claypool@yahoo.com', 'English', NULL, NULL);

-- Insert classes data
INSERT INTO Class (InstructorID) 
	VALUES ('1');
INSERT INTO Class (InstructorID) 
	VALUES ('2');
INSERT INTO Class (InstructorID) 
	VALUES ('3');
INSERT INTO Class (InstructorID) 
	VALUES ('1');
INSERT INTO Class (InstructorID) 
	VALUES ('5');
INSERT INTO Class (InstructorID) 
	VALUES ('3');
INSERT INTO Class (InstructorID) 
	VALUES ('6');
INSERT INTO Class (InstructorID) 
	VALUES ('1');
INSERT INTO Class (InstructorID) 
	VALUES ('1');
INSERT INTO Class (InstructorID) 
	VALUES ('5');

-- Add sections data
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('1', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('1', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('1', '0', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('2', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('2', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('3', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('3', '0', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('3', '0', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('3', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('3', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('1', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('2', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('2', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('2', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('1', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('3', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('1', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('1', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('2', '1', SYSDATETIME());
INSERT INTO Section (ClassID, posted, created_Datetime) 
	VALUES ('2', '0', SYSDATETIME());

-- Add Assignments
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (99, 100, SYSDATETIME(), DATEADD(WEEK, 1, SYSDATETIME()), 1, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (124, 150, SYSDATETIME(), DATEADD(WEEK, 2, SYSDATETIME()), 2, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (0, 150, SYSDATETIME(), DATEADD(WEEK, 2, SYSDATETIME()), 1, 1, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (21, 100, SYSDATETIME(), DATEADD(WEEK, 1, SYSDATETIME()), 2, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (89, 100, SYSDATETIME(), DATEADD(WEEK, 1, SYSDATETIME()), 4, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (3, 50, SYSDATETIME(), DATEADD(WEEK, 1, SYSDATETIME()), 1, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (60, 100, SYSDATETIME(), DATEADD(WEEK, 4, SYSDATETIME()), 0, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (0, 80, SYSDATETIME(), DATEADD(WEEK, 1, SYSDATETIME()), 0, 1, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (0, 80, SYSDATETIME(), DATEADD(WEEK, 1, SYSDATETIME()), 0, 1, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (70, 100, SYSDATETIME(), DATEADD(WEEK, 3, SYSDATETIME()), 1, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (121, 150, SYSDATETIME(), DATEADD(WEEK, 1, SYSDATETIME()), 2, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (0, 200, SYSDATETIME(), DATEADD(WEEK, 3, SYSDATETIME()), 1, 1, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (48, 100, SYSDATETIME(), DATEADD(DAY, 5, SYSDATETIME()), 4, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (69, 100, SYSDATETIME(), DATEADD(DAY, 1, SYSDATETIME()), 1, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (78, 200, SYSDATETIME(), DATEADD(DAY, 1, SYSDATETIME()), 1, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (10, 10, SYSDATETIME(), DATEADD(DAY, 6, SYSDATETIME()), 6, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (24, 25, SYSDATETIME(), DATEADD(DAY, 1, SYSDATETIME()), 1, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (5, 50, SYSDATETIME(), DATEADD(DAY, 4, SYSDATETIME()), 3, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (23, 60, SYSDATETIME(), DATEADD(DAY, 3, SYSDATETIME()), 2, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (70, 100, SYSDATETIME(), DATEADD(DAY, 9, SYSDATETIME()), 4, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (4, 10, SYSDATETIME(), DATEADD(DAY, 2, SYSDATETIME()), 2, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');
	INSERT INTO Assignment (scored_Points, points, start_Datetime, due_Datetime, attemptsNum, missing, assignment_Description, comment, assignmentFile, submissionFile) 
	VALUES (1, 5, SYSDATETIME(), DATEADD(DAY, 6, SYSDATETIME()), 1, 0, 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut.'
	, NULL, 'NULL', 'NULL');

-- Create quizes
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('3ZCgPo9Da8fy4IS', 10, SYSDATETIME(), DATEADD(DAY, 7, SYSDATETIME()), 10, DATEADD(MINUTE, 10, SYSDATETIME()), 'Please add instructions', 1, 5, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('a4TB7ibokWrK3AN', 10, SYSDATETIME(), DATEADD(DAY, 7, SYSDATETIME()), 17, DATEADD(MINUTE, 22, SYSDATETIME()), 'Please add instructions', 5, 6, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('H34rV7lh9mhKYPa', 32, SYSDATETIME(), DATEADD(DAY, 13, SYSDATETIME()), 19, DATEADD(MINUTE, 46, SYSDATETIME()), 'Please add instructions', 2, 23, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('05NifY1cYQhMD7Z', 38, SYSDATETIME(), DATEADD(DAY, 5, SYSDATETIME()), 20, DATEADD(MINUTE, 38, SYSDATETIME()), 'Please add instructions', 2, 18, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('Xm3Qj61kBLCXZ3o', 13, SYSDATETIME(), DATEADD(DAY, 11, SYSDATETIME()), 20, DATEADD(MINUTE, 23, SYSDATETIME()), 'Please add instructions', 4, 9, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('xHmuZ8e9q7mZsfb', 20, SYSDATETIME(), DATEADD(DAY, 1, SYSDATETIME()), 20, DATEADD(MINUTE, 36, SYSDATETIME()), 'Please add instructions', 2, 6, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('3E84qJIJeDfI6N0', 27, SYSDATETIME(), DATEADD(DAY, 20, SYSDATETIME()), 9, DATEADD(MINUTE, 35, SYSDATETIME()), 'Please add instructions', 5, 21, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('A8IElfF4JpLklSE', 20, SYSDATETIME(), DATEADD(DAY, 16, SYSDATETIME()), 19, DATEADD(MINUTE, 37, SYSDATETIME()), 'Please add instructions', 2, 20, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('hk7P95U8qTbEXP8', 14, SYSDATETIME(), DATEADD(DAY, 20, SYSDATETIME()), 10, DATEADD(MINUTE, 51, SYSDATETIME()), 'Please add instructions', 4, 7, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('imLNvBmAcwdzAAK', 10, SYSDATETIME(), DATEADD(DAY, 9, SYSDATETIME()), 6, DATEADD(MINUTE, 30, SYSDATETIME()), 'Please add instructions', 5, 8, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('LPJFVRTFvy5TMzx', 31, SYSDATETIME(), DATEADD(DAY, 13, SYSDATETIME()), 4, DATEADD(MINUTE, 40, SYSDATETIME()), 'Please add instructions', 5, 8, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('0eCxacIPpEQwSkm', 28, SYSDATETIME(), DATEADD(DAY, 15, SYSDATETIME()), 12, DATEADD(MINUTE, 29, SYSDATETIME()), 'Please add instructions', 4, 23, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('AXVxlW7dTJ2kx4X', 22, SYSDATETIME(), DATEADD(DAY, 8, SYSDATETIME()), 16, DATEADD(MINUTE, 21, SYSDATETIME()), 'Please add instructions', 6, 19, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('yHXqS6ggD1E2h5B', 28, SYSDATETIME(), DATEADD(DAY, 2, SYSDATETIME()), 13, DATEADD(MINUTE, 26, SYSDATETIME()), 'Please add instructions', 2, 27, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('I1vkcW5un93owbw', 30, SYSDATETIME(), DATEADD(DAY, 14, SYSDATETIME()), 4, DATEADD(MINUTE, 30, SYSDATETIME()), 'Please add instructions', 1, 26, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('9a2UBVxyvTEYfOg', 22, SYSDATETIME(), DATEADD(DAY, 11, SYSDATETIME()), 14, DATEADD(MINUTE, 34, SYSDATETIME()), 'Please add instructions', 3, 17, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('qnrm37jkp2nYu6Z', 10, SYSDATETIME(), DATEADD(DAY, 13, SYSDATETIME()), 17, DATEADD(MINUTE, 15, SYSDATETIME()), 'Please add instructions', 1, 4, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('hYWSdbIv0RNUWRa', 16, SYSDATETIME(), DATEADD(DAY, 16, SYSDATETIME()), 7, DATEADD(MINUTE, 38, SYSDATETIME()), 'Please add instructions', 2, 13, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('1WYLhFkqKafCAyV', 5, SYSDATETIME(), DATEADD(DAY, 14, SYSDATETIME()), 20, DATEADD(MINUTE, 33, SYSDATETIME()), 'Please add instructions', 5, 3, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('EUJDtZwa3AdHSlM', 24, SYSDATETIME(), DATEADD(DAY, 7, SYSDATETIME()), 5, DATEADD(MINUTE, 51, SYSDATETIME()), 'Please add instructions', 1, 7, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('73OKrYXqlcQguKB', 23, SYSDATETIME(), DATEADD(DAY, 13, SYSDATETIME()), 7, DATEADD(MINUTE, 23, SYSDATETIME()), 'Please add instructions', 4, 21, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('mSvc4sJQbm17nHl', 17, SYSDATETIME(), DATEADD(DAY, 3, SYSDATETIME()), 17, DATEADD(MINUTE, 36, SYSDATETIME()), 'Please add instructions', 4, 15, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('GgtcUxVNE0E3Ees', 27, SYSDATETIME(), DATEADD(DAY, 16, SYSDATETIME()), 15, DATEADD(MINUTE, 27, SYSDATETIME()), 'Please add instructions', 2, 17, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('xYh2RQxXlDzPPFl', 21, SYSDATETIME(), DATEADD(DAY, 13, SYSDATETIME()), 20, DATEADD(MINUTE, 41, SYSDATETIME()), 'Please add instructions', 3, 2, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('Y7fnuHg8FVA2ogw', 17, SYSDATETIME(), DATEADD(DAY, 16, SYSDATETIME()), 4, DATEADD(MINUTE, 37, SYSDATETIME()), 'Please add instructions', 2, 6, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('Z16d4xkMiJOClPi', 16, SYSDATETIME(), DATEADD(DAY, 20, SYSDATETIME()), 8, DATEADD(MINUTE, 20, SYSDATETIME()), 'Please add instructions', 1, 11, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('BqJmhDF8szHIfjk', 5, SYSDATETIME(), DATEADD(DAY, 12, SYSDATETIME()), 9, DATEADD(MINUTE, 46, SYSDATETIME()), 'Please add instructions', 3, 2, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('0cbC6aa5VAOBdTz', 33, SYSDATETIME(), DATEADD(DAY, 18, SYSDATETIME()), 7, DATEADD(MINUTE, 18, SYSDATETIME()), 'Please add instructions', 1, 4, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('lH95D4NxBMfr5lv', 24, SYSDATETIME(), DATEADD(DAY, 11, SYSDATETIME()), 11, DATEADD(MINUTE, 34, SYSDATETIME()), 'Please add instructions', 1, 7, 'NULL.json');
INSERT INTO Quiz (name, total_Points, published_Date, dueDate, numQuestions, timeLimit, instructions, attemptsNum, scored_Points, questionsFile)
	VALUES ('xrI2E9DnO2TUqSK', 35, SYSDATETIME(), DATEADD(DAY, 9, SYSDATETIME()), 16, DATEADD(MINUTE, 24, SYSDATETIME()), 'Please add instructions', 1, 31, 'NULL.json');

-- Enroll students in classes
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('2', '1', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('1', '3', '0', SYSDATETIME(), '0');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('3', '2', '0', SYSDATETIME(), '0');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('2', '5', '0', SYSDATETIME(), '0');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('3', '8', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('2', '6', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('1', '8', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('3', '3', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('2', '7', '0', SYSDATETIME(), '0');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('3', '4', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('8', '1', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('10', '4', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('8', '9', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('5', '10', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('2', '4', '0', SYSDATETIME(), '0');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('9', '5', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('3', '9', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled)
	VALUES ('7', '9', '0', SYSDATETIME(), '0');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('7', '10', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('2', '3', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled)
	VALUES ('8', '7', '0', SYSDATETIME(), '1');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('8', '5', '0', SYSDATETIME(), '0');
INSERT INTO ClassStudents (ClassID, StudentID, StudentGrade, Enrollment_Date, Currently_Enrolled) 
	VALUES ('4', '1', '0', SYSDATETIME(), '1');

-- Add assignments to sections
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('1', '4', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('2', '11', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('3', '7', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('4', '6', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('5', '3', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('6', '10', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('7', '8', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('8', '3', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('9', '11', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('1', '1', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('2', '2', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('4', '9', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('4', '5', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('3', '11', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('9', '10', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('9', '4', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('9', '8', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('8', '12', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('6', '4', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('5', '8', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('6', '17', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('9', '21', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('14', '22', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('3', '15', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('10', '13', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('18', '17', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('15', '18', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('7', '19', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('1', '22', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('11', '16', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('16', '19', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('19', '14', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('8', '13', '0', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('15', '16', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('2', '15', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('13', '16', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('13', '22', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('18', '21', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('1', '15', '1', SYSDATETIME());
INSERT INTO [Section Assignments](SectionID, AssignmentID, posted, addedOn) 
	VALUES ('12', '14', '1', SYSDATETIME());


-- Add quizes and sections to Section Quizes
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (7, 20, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (17, 17, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (7, 11, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (14, 18, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (5, 17, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (10, 27, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (14, 15, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (11, 15, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (20, 11, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (2, 13, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (3, 20, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (18, 1, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (12, 9, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (14, 4, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (9, 5, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (18, 8, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (10, 25, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (5, 26, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (9, 22, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (18, 23, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (14, 8, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (18, 26, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (1, 11, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (8, 27, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (3, 24, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (5, 11, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (20, 25, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (16, 30, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (9, 1, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (14, 10, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (12, 30, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (6, 22, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (1, 18, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (6, 21, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (10, 8, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (14, 6, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (3, 13, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (12, 19, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (16, 24, 1);
INSERT INTO [Section Quizes] (SectionID, QuizID, posted)
	VALUES (13, 9, 1);


/*
SELECT * FROM Quiz
SELECT * FROM Student
SELECT * FROM Class
SELECT * FROM ClassStudents
SELECT * FROM Section
SELECT * FROM Assignment
SELECT * FROM [Section Assignments]
*/