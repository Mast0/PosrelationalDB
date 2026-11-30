/// Задача технічного боргу та рефакторингу.
Class TaskTracker.Model.TechDebtTask Extends TaskTracker.Model.WorkItem
{

Property AffectedModule As %String [ Required ];

Property MaintainabilityGain As %Integer;

Property ImpactedFiles As list Of %String(MAXLEN = 250);

}
