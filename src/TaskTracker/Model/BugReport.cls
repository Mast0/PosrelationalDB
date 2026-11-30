/// Звіт про дефект у системі.
Class TaskTracker.Model.BugReport Extends TaskTracker.Model.WorkItem
{

Property Severity As %String [ Required ];

Property AffectedVersion As %String;

Property RootCause As %String(MAXLEN = 500);

Property ReproductionSteps As list Of %String(MAXLEN = 250);

}
