/// Вбудований клас контактних даних розробника (%SerialObject).
Class TaskTracker.Model.ContactInfo Extends (%SerialObject, %Populate)
{

Property Email As %String(MAXLEN = 120, POPSPEC = "##class(TaskTracker.Model.PopUtils).EmailGen()") [ Required ];

Property Phone As %String(POPSPEC = "USPhone()");

Property Telegram As %String(POPSPEC = "##class(TaskTracker.Model.PopUtils).TelegramGen()");

/// Довідник контактів усіх розробників.
Query Directory() As %SQLQuery(CONTAINID = 1)
{
SELECT %ID, CorporateId, FullName, Contacts_Email, Contacts_Phone, Contacts_Telegram
FROM TaskTracker_Model.Developer
ORDER BY FullName
}

}
