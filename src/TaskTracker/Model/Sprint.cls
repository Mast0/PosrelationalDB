/// Ітерація розробки (спринт) у межах проєкту.
Class TaskTracker.Model.Sprint Extends (%Persistent, %Populate)
{

Property Number As %Integer(MINVAL = 1, POPSPEC = "Integer(1,50)") [ Required ];

Property Goal As %String(MAXLEN = 250, POPSPEC = "Mission()") [ Required ];

Property StartDate As %Date(POPSPEC = "Date(67000,67800)") [ Required ];

Property EndDate As %Date(POPSPEC = "Date(67801,68000)") [ Required ];

Property CapacityHours As %Numeric(MAXVAL = 1000, MINVAL = 1, POPSPEC = "Integer(20,120)");

/// Обчислювана тривалість спринту в днях.
Property DurationDays As %Integer [ Calculated, SqlComputeCode = { Set {*}=##class(TaskTracker.Model.Sprint).CalcDurationDays({StartDate},{EndDate}) }, SqlComputed ];

Property ScrumMaster As TaskTracker.Model.Developer;

/// Батьківський проєкт (parent-children).
Relationship Project As TaskTracker.Model.Project [ Cardinality = parent, Inverse = Sprints ];

/// Задачі, заплановані у спринті (one-many).
Relationship Items As TaskTracker.Model.WorkItem [ Cardinality = many, Inverse = Sprint ];

/// Метод розрахунку тривалості спринту для обчислюваної властивості та SQL.
ClassMethod CalcDurationDays(startDate As %Date, endDate As %Date) As %Integer
{
    If (startDate = "") || (endDate = "") {
        Return 0
    }
    Return endDate - startDate
}

/// Геттер обчислюваної властивості (Expression-метод).
Method DurationDaysGet() As %Integer [ CodeMode = expression, ServerOnly = 1 ]
{
##class(TaskTracker.Model.Sprint).CalcDurationDays(..StartDate,..EndDate)
}

/// Заповнення батьківського проєкту та корекція EndDate > StartDate під час автогенерації.
Method OnPopulate() As %Status
{
    If ..StartDate '= "" {
        Set ..EndDate = ..StartDate + 7 + $Random(14)
    }
    If '$IsObject(..Project) {
        Set projId = ##class(TaskTracker.Model.PopUtils).RandomProjectId()
        If projId '= "" {
            Do ..ProjectSetObjectId(projId)
        }
    }
    Return $$$OK
}

/// Спринти обраного проєкту за його ключем через неявне з'єднання (->).
Query ByProjectKey(projectKey As %String) As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, Project->Key AS ProjectKey, Number, Goal, DurationDays, CapacityHours, ScrumMaster->FullName AS ScrumMasterName
FROM TaskTracker_Model.Sprint
WHERE Project->Key = :projectKey
ORDER BY Number
}

/// Агреговане навантаження спринту: кількість задач, години та вартість
ClassMethod GetWorkloadSummary(sprintId As %String, Output taskCount As %Integer, Output totalHours As %Numeric, Output totalCost As %Numeric) As %Status
{
    New SQLCODE
    Set taskCount = 0
    Set totalHours = 0
    Set totalCost = 0
    &sql(SELECT COUNT(*), SUM(BaseHours), SUM(EstimatedCost)
         INTO :taskCount, :totalHours, :totalCost
         FROM TaskTracker_Model.WorkItem
         WHERE Sprint = :sprintId)
    If (SQLCODE '= 0) && (SQLCODE '= 100) {
        Return $$$ERROR($$$GeneralError, "Помилка розрахунку навантаження спринту, SQLCODE="_SQLCODE)
    }
    Set taskCount = +$Get(taskCount)
    Set totalHours = +$Get(totalHours)
    Set totalCost = +$Get(totalCost)
    Return $$$OK
}

}
