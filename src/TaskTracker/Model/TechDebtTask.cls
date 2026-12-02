/// Задача технічного боргу та рефакторингу.
Class TaskTracker.Model.TechDebtTask Extends TaskTracker.Model.WorkItem
{

Property AffectedModule As %String(POPSPEC = "##class(TaskTracker.Model.PopUtils).ModuleGen()") [ Required ];

Property MaintainabilityGain As %Integer(MAXVAL = 10, MINVAL = 1, POPSPEC = "Integer(1,10)");

Property ImpactedFiles As list Of %String(MAXLEN = 250, POPSPEC = "##class(TaskTracker.Model.PopUtils).FileGen():3");

/// Вибірка задач технічного боргу за мінімальним виграшем підтримуваності.
Query HighImpact(minGain As %Integer = 5) As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, Code, Title, AffectedModule, MaintainabilityGain, Status, Assignee->FullName AS AssigneeName
FROM TaskTracker_Model.TechDebtTask
WHERE MaintainabilityGain >= :minGain
ORDER BY MaintainabilityGain DESC, Code
}

}
