/// Учасник команди розробки (збережений клас %Persistent).
Class TaskTracker.Model.Developer Extends (%Persistent, %Populate)
{

Property CorporateId As %String(MINLEN = 3, POPSPEC = "##class(TaskTracker.Model.PopUtils).CorporateIdGen()") [ Required ];

Index CorporateIdIndex On CorporateId [ IdKey, Unique ];

Property FullName As %String(MAXLEN = 120, POPSPEC = "Name()") [ Required ];

Property Role As %String(POPSPEC = "##class(TaskTracker.Model.PopUtils).RoleGen()") [ Required ];

Property HourlyRate As %Numeric(MAXVAL = 10000, MINVAL = 10, POPSPEC = "Integer(50,1500)") [ Required ];

Property YearsOfExperience As %Integer(MAXVAL = 60, MINVAL = 0, POPSPEC = "Integer(1,15)");

/// Вбудований об'єкт контактів (%SerialObject).
Property Contacts As TaskTracker.Model.ContactInfo;

/// Колекція-масив рівнів володіння навичками (ключ — назва навички, значення — рівень 1..10).
Property SkillLevels As array Of %Integer(MAXVAL = 10, MINVAL = 1, POPSPEC = "##class(TaskTracker.Model.PopUtils).SkillLevelGen():3:##class(TaskTracker.Model.PopUtils).SkillKeyGen()");

/// Пошук розробників за роллю із вказанням контактного email.
Query ByRole(role As %String = "Backend Developer") As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, CorporateId, FullName, "Role", HourlyRate, Contacts_Email
FROM TaskTracker_Model.Developer
WHERE "Role" = :role
ORDER BY HourlyRate DESC
}

/// Розрахунок середньої погодинної ставки за роллю
ClassMethod GetAverageRateByRole(role As %String, Output count As %Integer) As %Numeric
{
    New SQLCODE
    Set count = 0
    Set avgRate = 0
    &sql(SELECT COUNT(*), AVG(HourlyRate) INTO :count, :avgRate
         FROM TaskTracker_Model.Developer
         WHERE "Role" = :role)
    Set count = +$Get(count)
    If (SQLCODE '= 0) || (count = 0) {
        Return 0
    }
    Return $Normalize(+avgRate, 2)
}

}
