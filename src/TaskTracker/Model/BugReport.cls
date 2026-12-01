/// Звіт про дефект у системі.
Class TaskTracker.Model.BugReport Extends TaskTracker.Model.WorkItem
{

Property Severity As %String(VALUELIST = ",Minor,Major,Critical,Blocker") [ Required ];

Property AffectedVersion As %String(POPSPEC = "##class(TaskTracker.Model.PopUtils).VersionGen()");

Property RootCause As %String(MAXLEN = 500, POPSPEC = "Mission()");

Property ReproductionSteps As list Of %String(MAXLEN = 250, POPSPEC = "##class(TaskTracker.Model.PopUtils).StepGen():3");

}
