/// SOAP-клієнт (%SOAP.WebClient) для сервісу TaskTracker.Web.SoapService.
Class TaskTracker.Web.SoapClient Extends %SOAP.WebClient
{

Parameter LOCATION = "http://localhost:52773/csp/tasktracker/TaskTracker.Web.SoapService.cls";

Parameter NAMESPACE = "http://tasktracker.kpi.ua/soap";

Parameter SERVICENAME = "DeveloperSoapService";

Parameter SOAPVERSION = "1.1";

Parameter USECLASSNAMESPACES = 1;

Parameter OUTPUTTYPEATTRIBUTE = 1;

Method EnsureHttp10()
{
    If '$IsObject(..HttpRequest) {
        Set ..HttpRequest = ##class(%Net.HttpRequest).%New()
    }
    Set ..HttpRequest.HTTPVersion = "1.0"
    Quit
}

Method GetDeveloper(id As %String(REQUIRED=1)) As TaskTracker.Web.DeveloperDTO [ Final, ProcedureBlock = 1, SoapBindingStyle = document, SoapBodyUse = literal, WebMethod ]
{
    Do ..EnsureHttp10()
    Quit ..WebMethod("GetDeveloper").Invoke($this,"http://tasktracker.kpi.ua/soap/TaskTracker.Web.SoapService.GetDeveloper",.id)
}

Method GetAllDevelopers() As %ListOfObjects(ELEMENTTYPE="TaskTracker.Web.DeveloperDTO") [ Final, ProcedureBlock = 1, SoapBindingStyle = document, SoapBodyUse = literal, WebMethod ]
{
    Do ..EnsureHttp10()
    Quit ..WebMethod("GetAllDevelopers").Invoke($this,"http://tasktracker.kpi.ua/soap/TaskTracker.Web.SoapService.GetAllDevelopers")
}

Method CreateDeveloper(dev As TaskTracker.Web.DeveloperDTO(REQUIRED=1)) As %String [ Final, ProcedureBlock = 1, SoapBindingStyle = document, SoapBodyUse = literal, WebMethod ]
{
    Do ..EnsureHttp10()
    Quit ..WebMethod("CreateDeveloper").Invoke($this,"http://tasktracker.kpi.ua/soap/TaskTracker.Web.SoapService.CreateDeveloper",.dev)
}

Method UpdateDeveloper(id As %String(REQUIRED=1), dev As TaskTracker.Web.DeveloperDTO(REQUIRED=1)) As %String [ Final, ProcedureBlock = 1, SoapBindingStyle = document, SoapBodyUse = literal, WebMethod ]
{
    Do ..EnsureHttp10()
    Quit ..WebMethod("UpdateDeveloper").Invoke($this,"http://tasktracker.kpi.ua/soap/TaskTracker.Web.SoapService.UpdateDeveloper",.id,.dev)
}

Method DeleteDeveloper(id As %String(REQUIRED=1)) As %String [ Final, ProcedureBlock = 1, SoapBindingStyle = document, SoapBodyUse = literal, WebMethod ]
{
    Do ..EnsureHttp10()
    Quit ..WebMethod("DeleteDeveloper").Invoke($this,"http://tasktracker.kpi.ua/soap/TaskTracker.Web.SoapService.DeleteDeveloper",.id)
}

/// Демонстрація повного циклу CRUD через SOAP-клієнт.
ClassMethod Demo()
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }

    Write !,"--- Демонстрація SOAP-клієнта (TaskTracker.Web.SoapClient) ---",!
    Set client = ..%New()
    Do client.DeleteDeveloper("DEV-SOAP")

    Set dto = ##class(TaskTracker.Web.DeveloperDTO).%New()
    Set dto.CorporateId = "DEV-SOAP"
    Set dto.FullName = "SOAP Тест"
    Set dto.Role = "QA Engineer"
    Set dto.HourlyRate = 180
    Set dto.YearsOfExperience = 3
    Set dto.Email = "soap@example.com"
    Set dto.Phone = "+380502220001"
    Set dto.Telegram = "@soap_dev"

    Set res1 = client.CreateDeveloper(dto)
    Write "1. CreateDeveloper -> ",res1,!

    Set fetched = client.GetDeveloper("DEV-SOAP")
    If $IsObject(fetched) {
        Write "2. GetDeveloper -> ",fetched.CorporateId," | ",fetched.FullName," | ",fetched.Role," | ставка=",fetched.HourlyRate," | ",fetched.Email,!
    }

    Set dto.FullName = "SOAP Оновлено"
    Set dto.HourlyRate = 290
    Set dto.Email = "soap.updated@example.com"
    Set res3 = client.UpdateDeveloper("DEV-SOAP", dto)
    Write "3. UpdateDeveloper -> ",res3,!

    Set updated = client.GetDeveloper("DEV-SOAP")
    If $IsObject(updated) {
        Write "   Після оновлення -> ",updated.FullName," | ставка=",updated.HourlyRate," | ",updated.Email,!
    }

    Set res4 = client.DeleteDeveloper("DEV-SOAP")
    Write "4. DeleteDeveloper -> ",res4,!
    Quit
}

}
