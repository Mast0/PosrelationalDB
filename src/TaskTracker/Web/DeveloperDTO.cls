/// Об'єкт передачі даних (DTO) для серіалізації Developer у JSON (REST) та XML (SOAP).
Class TaskTracker.Web.DeveloperDTO Extends (%RegisteredObject, %XML.Adaptor, %JSON.Adaptor)
{

Property CorporateId As %String;

Property FullName As %String;

Property Role As %String;

Property HourlyRate As %Numeric;

Property YearsOfExperience As %Integer;

Property Email As %String;

Property Phone As %String;

Property Telegram As %String;

/// Створення DTO на основі збереженого об'єкта Developer.
ClassMethod FromDeveloper(dev As TaskTracker.Model.Developer) As TaskTracker.Web.DeveloperDTO
{
    Set dto = ..%New()
    If '$IsObject(dev) {
        Return dto
    }
    Set dto.CorporateId = dev.CorporateId
    Set dto.FullName = dev.FullName
    Set dto.Role = dev.Role
    Set dto.HourlyRate = dev.HourlyRate
    Set dto.YearsOfExperience = dev.YearsOfExperience
    If $IsObject(dev.Contacts) {
        Set dto.Email = dev.Contacts.Email
        Set dto.Phone = dev.Contacts.Phone
        Set dto.Telegram = dev.Contacts.Telegram
    }
    Return dto
}

/// Застосування полів DTO до об'єкта Developer (CorporateId встановлюється лише при створенні).
Method ApplyToDeveloper(dev As TaskTracker.Model.Developer, isNew As %Boolean = 0)
{
    If isNew {
        Set dev.CorporateId = ..CorporateId
    }
    Set dev.FullName = ..FullName
    Set dev.Role = ..Role
    Set dev.HourlyRate = ..HourlyRate
    Set dev.YearsOfExperience = ..YearsOfExperience
    Set dev.Contacts.Email = ..Email
    Set dev.Contacts.Phone = ..Phone
    Set dev.Contacts.Telegram = ..Telegram
    Quit
}

}
