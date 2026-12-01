/// Вбудований клас контактних даних розробника (%SerialObject).
Class TaskTracker.Model.ContactInfo Extends (%SerialObject, %Populate)
{

Property Email As %String(MAXLEN = 120, POPSPEC = "##class(TaskTracker.Model.PopUtils).EmailGen()") [ Required ];

Property Phone As %String(POPSPEC = "USPhone()");

Property Telegram As %String(POPSPEC = "##class(TaskTracker.Model.PopUtils).TelegramGen()");

}
