/// Ітерація розробки (спринт) у межах проєкту.
Class TaskTracker.Model.Sprint Extends %Persistent
{

Property Number As %Integer [ Required ];

Property Goal As %String(MAXLEN = 250) [ Required ];

Property StartDate As %Date [ Required ];

Property EndDate As %Date [ Required ];

Property CapacityHours As %Numeric;

/// Обчислювана тривалість спринту в днях.
Property DurationDays As %Integer [ Calculated, SqlComputeCode = { Set {*}=$Select(({StartDate}'="")&&({EndDate}'=""):({EndDate}-{StartDate}),1:0) }, SqlComputed ];

Property ScrumMaster As TaskTracker.Model.Developer;

/// Батьківський проєкт.
Relationship Project As TaskTracker.Model.Project [ Cardinality = parent, Inverse = Sprints ];

/// Задачі, заплановані у спринті (one-many).
Relationship Items As TaskTracker.Model.WorkItem [ Cardinality = many, Inverse = Sprint ];

Method DurationDaysGet() As %Integer
{
    If (..StartDate = "") || (..EndDate = "") {
        Return 0
    }
    Return ..EndDate - ..StartDate
}

}
