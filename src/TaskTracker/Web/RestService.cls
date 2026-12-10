/// RESTful сервіс (брокер %CSP.REST) для CRUD-операцій над TaskTracker.Model.Developer.
Class TaskTracker.Web.RestService Extends %CSP.REST
{

Parameter CHARSET = "utf-8";

Parameter CONTENTTYPE = "application/json";

Parameter HandleCorsRequest = 1;

Parameter UseSession = 0;

XData UrlMap [ XMLNamespace = "http://www.intersystems.com/urlmap" ]
{
<Routes>
  <Route Url="/developers" Method="GET" Call="GetAllDevelopers"/>
  <Route Url="/developers/:id" Method="GET" Call="GetDeveloper"/>
  <Route Url="/developers" Method="POST" Call="CreateDeveloper"/>
  <Route Url="/developers/:id" Method="PUT" Call="UpdateDeveloper"/>
  <Route Url="/developers/:id" Method="DELETE" Call="DeleteDeveloper"/>
</Routes>
}

/// Допоміжний вивід JSON-помилки з відповідним HTTP-статусом.
ClassMethod WriteError(httpStatus As %String, message As %String) As %Status
{
    Set %response.Status = httpStatus
    Set err = {}
    Set err.error = message
    Write err.%ToJSON()
    Return $$$OK
}

/// Читання UTF-8 тіла запиту %request.Content у рядок Unicode.
ClassMethod ReadRequestBody() As %String
{
    Set raw = ""
    If $IsObject(%request.Content) {
        Do %request.Content.Rewind()
        While '%request.Content.AtEnd {
            Set raw = raw_%request.Content.Read()
        }
    } Else {
        Set raw = %request.Content
    }
    Return $ZConvert(raw, "I", "UTF8")
}

/// Повертає JSON-масив усіх розробників.
ClassMethod GetAllDevelopers() As %Status
{
    Set arr = []
    Set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT ID FROM TaskTracker_Model.Developer ORDER BY CorporateId")
    While rs.%Next() {
        Set dev = ##class(TaskTracker.Model.Developer).%OpenId(rs.%GetData(1))
        Continue:'$IsObject(dev)
        Set dto = ##class(TaskTracker.Web.DeveloperDTO).FromDeveloper(dev)
        Set sc = dto.%JSONExportToString(.jsonStr)
        If $$$ISOK(sc) {
            Do arr.%Push(##class(%DynamicAbstractObject).%FromJSON(jsonStr))
        }
    }
    Write arr.%ToJSON()
    Return $$$OK
}

/// Повертає одного розробника за ID (CorporateId).
ClassMethod GetDeveloper(id As %String) As %Status
{
    Set dev = ##class(TaskTracker.Model.Developer).%OpenId(id)
    If '$IsObject(dev) {
        Return ..WriteError(..#HTTP404NOTFOUND, "Developer not found: "_id)
    }
    Set dto = ##class(TaskTracker.Web.DeveloperDTO).FromDeveloper(dev)
    Do dto.%JSONExport()
    Return $$$OK
}

/// Створює нового розробника з JSON-тіла запиту.
ClassMethod CreateDeveloper() As %Status
{
    Set dto = ##class(TaskTracker.Web.DeveloperDTO).%New()
    Set sc = dto.%JSONImport(..ReadRequestBody())
    If $$$ISERR(sc) {
        Return ..WriteError(..#HTTP400BADREQUEST, $System.Status.GetErrorText(sc))
    }

    Set dev = ##class(TaskTracker.Model.Developer).%New()
    Do dto.ApplyToDeveloper(dev, 1)
    Set sc = dev.%Save()
    If $$$ISERR(sc) {
        Return ..WriteError(..#HTTP400BADREQUEST, $System.Status.GetErrorText(sc))
    }

    Set %response.Status = ..#HTTP201CREATED
    Set savedDto = ##class(TaskTracker.Web.DeveloperDTO).FromDeveloper(dev)
    Do savedDto.%JSONExport()
    Return $$$OK
}

/// Оновлює існуючого розробника за ID (CorporateId).
ClassMethod UpdateDeveloper(id As %String) As %Status
{
    Set dev = ##class(TaskTracker.Model.Developer).%OpenId(id)
    If '$IsObject(dev) {
        Return ..WriteError(..#HTTP404NOTFOUND, "Developer not found: "_id)
    }

    Set dto = ##class(TaskTracker.Web.DeveloperDTO).%New()
    Set sc = dto.%JSONImport(..ReadRequestBody())
    If $$$ISERR(sc) {
        Return ..WriteError(..#HTTP400BADREQUEST, $System.Status.GetErrorText(sc))
    }

    Do dto.ApplyToDeveloper(dev, 0)
    Set sc = dev.%Save()
    If $$$ISERR(sc) {
        Return ..WriteError(..#HTTP400BADREQUEST, $System.Status.GetErrorText(sc))
    }

    Set updatedDto = ##class(TaskTracker.Web.DeveloperDTO).FromDeveloper(dev)
    Do updatedDto.%JSONExport()
    Return $$$OK
}

/// Видаляє розробника за ID (CorporateId).
ClassMethod DeleteDeveloper(id As %String) As %Status
{
    If '##class(TaskTracker.Model.Developer).%ExistsId(id) {
        Return ..WriteError(..#HTTP404NOTFOUND, "Developer not found: "_id)
    }
    Set sc = ##class(TaskTracker.Model.Developer).%DeleteId(id)
    If $$$ISERR(sc) {
        Return ..WriteError(..#HTTP400BADREQUEST, $System.Status.GetErrorText(sc))
    }
    Set res = {"deleted":true}
    Set res.id = id
    Write res.%ToJSON()
    Return $$$OK
}

}
