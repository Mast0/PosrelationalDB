/// Задача на розробку нової функціональності.
Class TaskTracker.Model.FeatureTask Extends TaskTracker.Model.WorkItem
{

Property StoryPoints As %Integer(MAXVAL = 21, MINVAL = 1, POPSPEC = "Integer(1,13)") [ Required ];

Property IsCustomerFacing As %Boolean;

Property AcceptanceCriteria As list Of %String(MAXLEN = 250, POPSPEC = "##class(TaskTracker.Model.PopUtils).CriteriaGen():3");

}
