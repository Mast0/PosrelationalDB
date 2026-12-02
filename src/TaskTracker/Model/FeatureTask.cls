/// Задача на розробку нової функціональності.
Class TaskTracker.Model.FeatureTask Extends TaskTracker.Model.WorkItem
{

Property StoryPoints As %Integer(MAXVAL = 21, MINVAL = 1, POPSPEC = "Integer(1,13)") [ Required ];

Property IsCustomerFacing As %Boolean;

Property AcceptanceCriteria As list Of %String(MAXLEN = 250, POPSPEC = "##class(TaskTracker.Model.PopUtils).CriteriaGen():3");

/// Вибірка задач на нову функціональність із мінімальною кількістю Story Points.
Query ByMinStoryPoints(minPoints As %Integer = 1) As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, Code, Title, StoryPoints, IsCustomerFacing, Status, Assignee->FullName AS AssigneeName
FROM TaskTracker_Model.FeatureTask
WHERE StoryPoints >= :minPoints
ORDER BY StoryPoints DESC, Code
}

}
