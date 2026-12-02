/// Звіт про дефект у системі.
Class TaskTracker.Model.BugReport Extends TaskTracker.Model.WorkItem
{

Property Severity As %String(VALUELIST = ",Minor,Major,Critical,Blocker") [ Required ];

Property AffectedVersion As %String(POPSPEC = "##class(TaskTracker.Model.PopUtils).VersionGen()");

Property RootCause As %String(MAXLEN = 500, POPSPEC = "Mission()");

Property ReproductionSteps As list Of %String(MAXLEN = 250, POPSPEC = "##class(TaskTracker.Model.PopUtils).StepGen():3");

/// Вибірка дефектів за критичністю з неявним з'єднанням до виконавця та проєкту.
Query BySeverity(severity As %String = "Critical") As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, Code, Title, Severity, AffectedVersion, Status, Assignee->FullName AS AssigneeName, Sprint->Project->Key AS ProjectKey
FROM TaskTracker_Model.BugReport
WHERE Severity = :severity
ORDER BY Code
}

}
