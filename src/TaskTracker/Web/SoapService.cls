/// SOAP веб-сервіс для CRUD-операцій над TaskTracker.Model.Developer.
Class TaskTracker.Web.SoapService Extends %SOAP.WebService
{

Parameter SERVICENAME = "DeveloperSoapService";

Parameter NAMESPACE = "http://tasktracker.kpi.ua/soap";

Parameter USECLASSNAMESPACES = 1;

Parameter SOAPVERSION = "1.1";

Parameter UseSession = 0;

/// Отримання розробника за CorporateId.
Method GetDeveloper(id As %String(REQUIRED=1)) As TaskTracker.Web.DeveloperDTO [ WebMethod ]
{
    Set dev = ##class(TaskTracker.Model.Developer).%OpenId(id)
    If '$IsObject(dev) {
        Return ""
    }
    Return ##class(TaskTracker.Web.DeveloperDTO).FromDeveloper(dev)
}

/// Отримання списку всіх розробників.
Method GetAllDevelopers() As %ListOfObjects(ELEMENTTYPE="TaskTracker.Web.DeveloperDTO") [ WebMethod ]
{
    Set list = ##class(%ListOfObjects).%New()
    Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT ID FROM TaskTracker_Model.Developer ORDER BY CorporateId")
    While rs.%Next() {
        Set dev = ##class(TaskTracker.Model.Developer).%OpenId(rs.%GetData(1))
        Continue:'$IsObject(dev)
        Do list.Insert(##class(TaskTracker.Web.DeveloperDTO).FromDeveloper(dev))
    }
    Return list
}

/// Створення нового розробника.
Method CreateDeveloper(dev As TaskTracker.Web.DeveloperDTO(REQUIRED=1)) As %String [ WebMethod ]
{
    Set obj = ##class(TaskTracker.Model.Developer).%New()
    Do dev.ApplyToDeveloper(obj, 1)
    Set sc = obj.%Save()
    If $$$ISERR(sc) {
        Return "ERROR:"_$System.Status.GetErrorText(sc)
    }
    Return "OK:"_obj.%Id()
}

/// Оновлення існуючого розробника за CorporateId.
Method UpdateDeveloper(id As %String(REQUIRED=1), dev As TaskTracker.Web.DeveloperDTO(REQUIRED=1)) As %String [ WebMethod ]
{
    Set obj = ##class(TaskTracker.Model.Developer).%OpenId(id)
    If '$IsObject(obj) {
        Return "ERROR:Developer not found: "_id
    }
    Do dev.ApplyToDeveloper(obj, 0)
    Set sc = obj.%Save()
    If $$$ISERR(sc) {
        Return "ERROR:"_$System.Status.GetErrorText(sc)
    }
    Return "OK:"_obj.%Id()
}

/// Видалення розробника за CorporateId.
Method DeleteDeveloper(id As %String(REQUIRED=1)) As %String [ WebMethod ]
{
    If '##class(TaskTracker.Model.Developer).%ExistsId(id) {
        Return "ERROR:Developer not found: "_id
    }
    Set sc = ##class(TaskTracker.Model.Developer).%DeleteId(id)
    If $$$ISERR(sc) {
        Return "ERROR:"_$System.Status.GetErrorText(sc)
    }
    Return "OK:"_id
}

}
