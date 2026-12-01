/// ІТ-проєкт, що містить команду розробників та спринти.
Class TaskTracker.Model.Project Extends (%Persistent, %Populate)
{

Property Key As %String(MAXLEN = 16, MINLEN = 2, POPSPEC = "##class(TaskTracker.Model.PopUtils).ProjectKeyGen()") [ Required ];

Index KeyIndex On Key [ Unique ];

Property Name As %String(MAXLEN = 150, POPSPEC = "Company()") [ Required ];

Property AllocatedBudget As %Numeric(MINVAL = 0, POPSPEC = "Integer(10000,200000)");

Property TeamLead As TaskTracker.Model.Developer;

Property Team As list Of TaskTracker.Model.Developer(POPSPEC = ":3");

/// Дочірні спринти проєкту (відношення parent-children, каскадне видалення).
Relationship Sprints As TaskTracker.Model.Sprint [ Cardinality = children, Inverse = Project ];

}
