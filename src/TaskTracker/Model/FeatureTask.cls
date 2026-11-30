/// Задача на розробку нової функціональності.
Class TaskTracker.Model.FeatureTask Extends TaskTracker.Model.WorkItem
{

Property StoryPoints As %Integer [ Required ];

Property IsCustomerFacing As %Boolean;

Property AcceptanceCriteria As list Of %String(MAXLEN = 250);

}
