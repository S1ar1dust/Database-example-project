-- Jared Esquivel
USE LMS
GO

-- 1.) Queries 
	-- 1.1.) Find all the classes that a student is ever enrolled in using student id. (you can hardcode the student id in where condition)
	SELECT cs.ClassID FROM ClassStudents cs
	WHERE cs.StudentID = 5

	-- 1.2.) Find all the classes that a student is currently enrolled in using student id
	SELECT cs.ClassID FROM ClassStudents cs
	WHERE cs.StudentID = 5 AND Currently_Enrolled = 1

	-- 1.3.) List assignments and grades for each assignment for a student for a particular class using student id and class id.  Also, sort the assignment by the assignment due date
	SELECT a.AssignmentID, a.points, a.scored_Points FROM ClassStudents cs
	INNER JOIN Section s
	ON s.ClassID = cs.ClassID
	INNER JOIN [Section Assignments] sa
	ON sa.SectionID = s.SectionID
	INNER JOIN Assignment a
	ON a.AssignmentID = sa.AssignmentID
	WHERE cs.StudentID = 5 AND cs.ClassID = 3
	ORDER BY a.due_Datetime
	
	-- 1.4.) List all the students enrolled in a particular class
	SELECT * FROM ClassStudents cs
	WHERE cs.ClassID = 2
	
	-- 1.5.) List first name, last name of all the students ordered by the last name who will be taking one or more courses under a particular instructor. (Use instructor id)
	SELECT s.firstName, s.lastName FROM Student s	
	INNER JOIN ClassStudents cs
	ON cs.StudentID = s.StudentID
	INNER JOIN Class c
	ON c.ClassID = cs.ClassID
	INNER JOIN Instructor i
	ON i.InstructorID = c.InstructorID
	WHERE i.InstructorID = 6
	ORDER BY s.lastName
	
	-- 1.6.) List the average assignment score for each assignment for a particular class. (using class id or section id)
	SELECT AVG(a.scored_Points) FROM Class c
	INNER JOIN Section s
	ON s.ClassID = c.ClassID
	INNER JOIN [Section Assignments] sa
	ON sa.SectionID = s.SectionID
	INNER JOIN Assignment a
	ON a.AssignmentID = sa.AssignmentID
	WHERE c.ClassID = 3

	-- 1.7.) List all currently posted sections for a particular class. (This is to see what will be displayed for students on their website)
	SELECT s.SectionID FROM Class c
	INNER JOIN Section s
	ON s.ClassID = c.ClassID
	WHERE c.ClassID = 3 AND s.posted = 1
	
	-- 1.8.) Show all classes that an instructor teaches using an instructors name. (This is to show what classes an instructor teaches.)
	SELECT c.ClassID FROM Instructor i 
	INNER JOIN Class c
	ON c.InstructorID = i.InstructorID
	WHERE i.firstName = 'Alcaeus' AND i.lastName = 'Endre'
	
	-- 1.9.) Show the average score on a given assignment and class. (This is show that when a student goes to check their grade there is an average of the classes scores)
	SELECT AVG(a.scored_Points) FROM ClassStudents cs
	INNER JOIN Section sec
	ON sec.ClassID = cs.ClassID
	INNER JOIN [Section Assignments] sa
	ON sa.SectionID = sec.SectionID
	INNER JOIN Assignment a
	ON a.AssignmentID = sa.AssignmentID
	WHERE cs.ClassID = 2 AND a.assignmentID = 6
	
	-- 1.10.) Show all students who are got less than half of the points on a given quiz for a particular class. (This is for instructors to see who is doing poorly on a given quiz)
	SELECT cs.StudentID FROM ClassStudents cs
	INNER JOIN Section s
	ON s.ClassID = cs.ClassID
	INNER JOIN [Section Quizes] sq
	ON sq.SectionID = s.SectionID
	INNER JOIN Quiz q
	ON q.QuizID = sq.QuizID
	WHERE sq.QuizID = 11 AND cs.ClassID = 2 AND q.scored_Points < (q.total_Points/2)

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 2.) Stored Procedure (NOT FINISHED)
	-- 2.1.) TODO list that appears for the instructor. Write a stored procedure that will return all the assignments that are due this week in any of the class for an 
	--		 instructor. The stored procedure will take as its input instructor id and use the select statement to print the assignment
	DROP PROCEDURE IF EXISTS AssignmentsDueThisWeek
	GO

	CREATE PROCEDURE AssignmentsDueThisWeek (@InstructorID INT)
	AS
	SELECT DISTINCT sa.AssignmentID, a.start_Datetime, a.due_Datetime FROM Instructor i
	INNER JOIN Class c
	ON c.InstructorID = i.InstructorID
	INNER JOIN Section s
	ON s.ClassID = c.ClassID
	INNER JOIN [Section Assignments] sa
	ON sa.SectionID = s.SectionID
	INNER JOIN Assignment a
	ON a.AssignmentID = sa.AssignmentID
	WHERE DATEPART(WEEK, a.start_Datetime) = DATEPART(WEEK, a.due_Datetime) AND i.InstructorID = @InstructorID
	ORDER BY a.start_Datetime, a.due_Datetime
	GO
	
	-- (Test cases)
	execute AssignmentsDueThisWeek @InstructorID = '1'
	execute AssignmentsDueThisWeek @InstructorID = '2'
	execute AssignmentsDueThisWeek @InstructorID = '3'

	-- 2.2.) Create a Stored Procedure that will display the student(s) who has the lowest assignment score in a given class (Input is ClassID)
	DROP PROCEDURE IF EXISTS lowestScoreStudentInClass
	GO

	CREATE PROCEDURE lowestScoreStudentInClass (@ClassID INT)
	AS
		SELECT DISTINCT s.firstName, s.lastName, a.scored_Points FROM Student s
		INNER JOIN ClassStudents cs
		ON cs.StudentID = s.StudentID
		INNER JOIN Class c
		ON c.ClassID = cs.ClassID
		INNER JOIN Section sec
		ON sec.ClassID = c.ClassID
		INNER JOIN [Section Assignments] sa
		ON sa.SectionID = sec.SectionID
		INNER JOIN Assignment a
		ON a.AssignmentID = sa.AssignmentID
		WHERE c.ClassID = @ClassID AND a.scored_Points = 
			(SELECT MIN(a.scored_Points) FROM Student s
			INNER JOIN ClassStudents cs
			ON cs.StudentID = s.StudentID
			INNER JOIN Class c
			ON c.ClassID = cs.ClassID
			INNER JOIN Section sec
			ON sec.ClassID = c.ClassID
			INNER JOIN [Section Assignments] sa
			ON sa.SectionID = sec.SectionID
			INNER JOIN Assignment a
			ON a.AssignmentID = sa.AssignmentID
			WHERE c.ClassID = @ClassID)
	GO

	-- Test cases
	EXECUTE lowestScoreStudentInClass @ClassID = '1'
	EXECUTE lowestScoreStudentInClass @ClassID = '2'
	EXECUTE lowestScoreStudentInClass @ClassID = '3'

	-- 2.3.) Create a Stored Procedure to update a score on an assignment by inputing the AssignmentID and new score.
	DROP PROCEDURE IF EXISTS spUpdateAssignment
	GO
	CREATE PROCEDURE spUpdateAssignment (@AssignmentID INT, @newScore INT)
	AS

		UPDATE Assignment SET scored_Points = @newScore
		WHERE AssignmentID = @AssignmentID
	GO

	-- Test cases
	EXECUTE spUpdateAssignment @AssignmentID = 3, @newScore = 5
	
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 3.) Function
	-- 3.1.) Write a function that will return the number of students who miss two or more assignments for a particular class. (Use classid or sectionid as input)
	
	DROP FUNCTION IF EXISTS TwoPlusMissing_StudentAssignments
	GO

	CREATE FUNCTION TwoPlusMissing_StudentAssignments (@Classid INT)
	RETURNS INT
	AS
	BEGIN
		DECLARE @tempNumStudents INT

		SET @tempNumStudents =
		(SELECT COUNT(*) AS 'Numuber of Students' FROM 
			(SELECT DISTINCT s.firstName, s.lastName FROM Student s
			INNER JOIN ClassStudents cs
			ON cs.StudentID = s.StudentID
			INNER JOIN Class c
			ON c.ClassID = cs.ClassID
			INNER JOIN Section sec
			ON sec.ClassID = c.ClassID
			INNER JOIN [Section Assignments] sa
			ON sa.SectionID = sec.SectionID
			INNER JOIN Assignment a
			ON a.AssignmentID = sa.AssignmentID
			WHERE c.ClassID = @Classid AND a.missing = 1) AS TwoPlusMissing_Students)
		
		RETURN @tempNumStudents
	END
	GO

	-- 3.2.) Create a Function that returns the lowest score on a quiz for student in a given class so that the quiz may be dropped (Will use StudentID and ClassID as the input paramaters)
	DROP FUNCTION IF EXISTS lowestStudentQuizInClass
	GO

	CREATE FUNCTION lowestStudentQuizInClass (@StudentID INT, @Classid INT)
	RETURNS INT
	AS
	BEGIN
		DECLARE @tempQuizID INT

		SELECT @tempQuizID = 
		(SELECT q.QuizID FROM ClassStudents cs
		INNER JOIN Section s
		ON s.ClassID = cs.ClassID
		INNER JOIN [Section Quizes] sq
		ON sq.SectionID = s.SectionID
		INNER JOIN Quiz q
		ON q.QuizID = sq.QuizID
		WHERE cs.StudentID = @StudentID AND cs.ClassID = @Classid
		GROUP BY q.QuizID
		HAVING MIN(ROUND((CAST(q.scored_Points AS FLOAT)/CAST(q.total_Points AS FLOAT)), 2)) =
			(SELECT MIN(ROUND((CAST(q.scored_Points AS FLOAT)/CAST(q.total_Points AS FLOAT)), 2)) FROM ClassStudents cs
			INNER JOIN Section s
			ON s.ClassID = cs.ClassID
			INNER JOIN [Section Quizes] sq
			ON sq.SectionID = s.SectionID
			INNER JOIN Quiz q
			ON q.QuizID = sq.QuizID
			WHERE cs.StudentID = @StudentID AND cs.ClassID = @Classid))
		
		RETURN @tempQuizID
	END
	GO

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 4.) Trigger
	-- 4.1.) Whenever any change is made in the score of any assignment, the trigger is used to update the final score. You can come with any reasonable formula to compute the final 
	--		 score based on assignments/exams/quizzes etc
	DROP TRIGGER IF EXISTS updateFinalScore
	GO
	
	CREATE TRIGGER updateFinalScore ON Assignment
	FOR UPDATE
	AS
	IF UPDATE(scored_Points)
	BEGIN
		DECLARE @updatedAssignmentID INT
		DECLARE @updateStudentID INT
		DECLARE @updateClassID INT
		SELECT @updatedAssignmentID = (SELECT AssignmentID FROM deleted)

		CREATE TABLE tempstudents (
			StudentID INT NOT NULL,
			ClassID INT NOT NULL
		);

		INSERT INTO tempstudents (StudentID, ClassID) 
			SELECT cs.StudentID, cs.ClassID FROM ClassStudents cs
			INNER JOIN Section s
			ON S.ClassID = cs.ClassID
			INNER JOIN [Section Assignments] sa
			ON sa.SectionID = s.SectionID
			INNER JOIN Assignment a
			ON a.AssignmentID = sa.AssignmentID
			WHERE a.AssignmentID = @updatedAssignmentID

		DECLARE tempCursor CURSOR FOR SELECT StudentID, CLassID FROM tempstudents
		OPEN tempCursor
		FETCH NEXT FROM tempCursor INTO @updateStudentID, @updateClassID
		WHILE @@FETCH_STATUS = 0
			BEGIN
				UPDATE ClassStudents set StudentGrade = (
				SELECT SUM(a.scored_Points)/COUNT(*) FROM ClassStudents cs
				INNER JOIN Section s
				ON S.ClassID = cs.ClassID
				INNER JOIN [Section Assignments] sa
				ON sa.SectionID = s.SectionID
				INNER JOIN Assignment a
				ON a.AssignmentID = sa.AssignmentID
				WHERE cs.StudentID = @updateStudentID AND cs.ClassID = @updateClassID
				)
				WHERE StudentID = @updateStudentID AND ClassID = @updateClassID

				FETCH NEXT FROM tempCursor INTO @updateStudentID, @updateClassID
			END
		CLOSE tempCursor
		DEALLOCATE tempCursor
		DROP TABLE tempstudents
	END
	GO

	-- Test line
	--UPDATE Assignment SET scored_Points = 10 WHERE AssignmentID = 4

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 5.) Indexes
	-- 5.1.) Non-clustered index 1: (name it here)
	CREATE INDEX sectionAssignmentsIndex ON [Section Assignments] (SectionID)

	-- 5.2.) Non-clustered index 2: (name it here)
	CREATE INDEX postsIndex ON Post (PostID)
	
	-- 5.3.) Justification of both non-clustered indexes 
	/*
	My justification for sectionAssignmentsIndex is that the table is going to get very big quite quickly as it needs to help with matching all assignments to their 
	respective class sections and to help with data retrieval from this table the index will help a lot but there is the downside that this table can get updated often 
	as many instructors will be creating new assignments or section leading to this table and its index to get bigger. Second is the postsIndex which also will get updated 
	often but not nearly as much as sectionAssignmentsIndex. This is because this table has to contain all posts on a discussion for all classes so this table is going to 
	need indexes to be able to quickly retrieve the posts to display them on the website when viewed.
	*/