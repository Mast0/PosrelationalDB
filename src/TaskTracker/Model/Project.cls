/// ІТ-проєкт, що містить команду розробників та спринти.
Class TaskTracker.Model.Project Extends %Persistent
{

Property Key As %String [ Required ];

Index KeyIndex On Key [ Unique ];

Property Name As %String(MAXLEN = 150) [ Required ];

Property AllocatedBudget As %Numeric;

Property TeamLead As TaskTracker.Model.Developer;

Property Team As list Of TaskTracker.Model.Developer;

/// Дочірні спринти проєкту з каскадним видаленням.
Relationship Sprints As TaskTracker.Model.Sprint [ Cardinality = children, Inverse = Project ];

}
