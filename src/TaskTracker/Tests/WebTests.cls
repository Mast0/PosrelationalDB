/// Юніт-тести (%UnitTest.TestCase) для CSP, RESTful та SOAP сервісів і клієнтів (КП №8).
Class TaskTracker.Tests.WebTests Extends %UnitTest.TestCase
{

Method OnBeforeAllTests() As %Status
{
    If '##class(TaskTracker.Model.Developer).%ExistsId("DEV-1") {
        Do ##class(TaskTracker.Model.Demo).Run()
    }
    Do ##class(TaskTracker.Model.Developer).%DeleteId("DEV-REST-T")
    Do ##class(TaskTracker.Model.Developer).%DeleteId("DEV-SOAP-T")
    Return $$$OK
}

Method OnAfterAllTests() As %Status
{
    Do ##class(TaskTracker.Model.Developer).%DeleteId("DEV-REST-T")
    Do ##class(TaskTracker.Model.Developer).%DeleteId("DEV-SOAP-T")
    Return $$$OK
}

/// Читання текстового тіла HTTP-відповіді як рядка Unicode.
Method ReadHttpBody(req As %Net.HttpRequest) As %String
{
    If '$IsObject(req.HttpResponse) || '$IsObject(req.HttpResponse.Data) {
        Return ""
    }
    Set body = ""
    Do req.HttpResponse.Data.Rewind()
    While 'req.HttpResponse.Data.AtEnd {
        Set body = body_req.HttpResponse.Data.Read()
    }
    Return body
}

/// Перевірка CRUD через RESTful сервіс і клієнт (POST / GET / PUT / DELETE).
Method TestRestCrud()
{
    Set dto = ##class(TaskTracker.Web.DeveloperDTO).%New()
    Set dto.CorporateId = "DEV-REST-T"
    Set dto.FullName = "REST Юніт"
    Set dto.Role = "Backend Developer"
    Set dto.HourlyRate = 250
    Set dto.YearsOfExperience = 4
    Set dto.Email = "rest.t@example.com"
    Set dto.Phone = "+380501112233"
    Set dto.Telegram = "@rest_unit"

    Set created = ##class(TaskTracker.Web.RestClient).Create(dto, .code)
    Do $$$AssertEquals(code, 201, "REST POST creates developer with HTTP 201")
    Do $$$AssertEquals(created.FullName, "REST Юніт", "REST POST preserves UTF-8 FullName")

    Set fetched = ##class(TaskTracker.Web.RestClient).GetById("DEV-REST-T", .code)
    Do $$$AssertEquals(code, 200, "REST GET by ID returns HTTP 200")
    Do $$$AssertEquals(fetched.CorporateId, "DEV-REST-T", "REST GET returns CorporateId")

    Set all = ##class(TaskTracker.Web.RestClient).GetAll(.code)
    Do $$$AssertEquals(code, 200, "REST GET all returns HTTP 200")
    Do $$$AssertTrue($IsObject(all) && (all.%Size() >= 1), "REST GET all returns non-empty array")

    Set dto.FullName = "REST Оновлено"
    Set dto.HourlyRate = 330
    Set updated = ##class(TaskTracker.Web.RestClient).Update("DEV-REST-T", dto, .code)
    Do $$$AssertEquals(code, 200, "REST PUT returns HTTP 200")
    Do $$$AssertEquals(updated.FullName, "REST Оновлено", "REST PUT updated FullName")
    Do $$$AssertEquals(+updated.HourlyRate, 330, "REST PUT updated HourlyRate")

    Set deleted = ##class(TaskTracker.Web.RestClient).Delete("DEV-REST-T", .code)
    Do $$$AssertEquals(code, 200, "REST DELETE returns HTTP 200")
    Do ..ReadHttpBody(##class(%Net.HttpRequest).%New())
    Do ##class(TaskTracker.Web.RestClient).GetById("DEV-REST-T", .codeAfter)
    Do $$$AssertEquals(codeAfter, 404, "REST GET after DELETE returns HTTP 404")
}

/// Перевірка WSDL та CRUD через SOAP сервіс і клієнт.
Method TestSoapCrud()
{
    Set req = ##class(%Net.HttpRequest).%New()
    Set req.Server = "localhost", req.Port = 52773, req.HTTPVersion = "1.0"
    Do $$$AssertStatusOK(req.Get("/csp/tasktracker/TaskTracker.Web.SoapService.cls?WSDL"), "WSDL request succeeds")
    Do $$$AssertEquals(req.HttpResponse.StatusCode, 200, "SOAP WSDL returns HTTP 200")
    Set wsdl = ..ReadHttpBody(req)
    Do $$$AssertTrue(wsdl["DeveloperSoapService", "WSDL contains DeveloperSoapService")

    Set client = ##class(TaskTracker.Web.SoapClient).%New()
    Set dto = ##class(TaskTracker.Web.DeveloperDTO).%New()
    Set dto.CorporateId = "DEV-SOAP-T"
    Set dto.FullName = "SOAP Юніт"
    Set dto.Role = "QA Engineer"
    Set dto.HourlyRate = 220
    Set dto.YearsOfExperience = 3
    Set dto.Email = "soap.t@example.com"
    Set dto.Phone = "+380502223344"
    Set dto.Telegram = "@soap_unit"

    Set resCreate = client.CreateDeveloper(dto)
    Do $$$AssertEquals(resCreate, "OK:DEV-SOAP-T", "SOAP CreateDeveloper succeeds")

    Set fetched = client.GetDeveloper("DEV-SOAP-T")
    Do $$$AssertTrue($IsObject(fetched), "SOAP GetDeveloper returns DTO")
    Do $$$AssertEquals(fetched.FullName, "SOAP Юніт", "SOAP GetDeveloper returns UTF-8 FullName")

    Set all = client.GetAllDevelopers()
    Do $$$AssertTrue($IsObject(all) && (all.Count() >= 1), "SOAP GetAllDevelopers returns non-empty list")

    Set dto.FullName = "SOAP Оновлено"
    Set dto.HourlyRate = 410
    Set resUpdate = client.UpdateDeveloper("DEV-SOAP-T", dto)
    Do $$$AssertEquals(resUpdate, "OK:DEV-SOAP-T", "SOAP UpdateDeveloper succeeds")

    Set reopened = client.GetDeveloper("DEV-SOAP-T")
    Do $$$AssertTrue($IsObject(reopened), "SOAP GetDeveloper after update returns DTO")
    Do $$$AssertEquals(reopened.FullName, "SOAP Оновлено", "SOAP UpdateDeveloper persisted FullName")
    Do $$$AssertEquals(+reopened.HourlyRate, 410, "SOAP UpdateDeveloper persisted HourlyRate")

    Set resDel = client.DeleteDeveloper("DEV-SOAP-T")
    Do $$$AssertEquals(resDel, "OK:DEV-SOAP-T", "SOAP DeleteDeveloper succeeds")
    Do $$$AssertNotTrue(##class(TaskTracker.Model.Developer).%ExistsId("DEV-SOAP-T"), "Developer deleted from DB")
}

/// Перевірка компіляції та рендерингу CSP-сторінок із таблицею з БД і формами REST/SOAP.
Method TestCspPages()
{
    Do $$$AssertTrue(##class(%Dictionary.CompiledClass).%ExistsId("csp.developers"), "csp.developers compiled")
    Do $$$AssertTrue(##class(%Dictionary.CompiledClass).%ExistsId("csp.developerform"), "csp.developerform compiled")
    Do $$$AssertTrue(##class(%Dictionary.CompiledClass).%ExistsId("csp.soapaction"), "csp.soapaction compiled")

    Set req = ##class(%Net.HttpRequest).%New()
    Set req.Server = "localhost", req.Port = 52773, req.HTTPVersion = "1.0"

    Do $$$AssertStatusOK(req.Get("/csp/tasktracker/developers.csp"), "GET developers.csp succeeds")
    Do $$$AssertEquals(req.HttpResponse.StatusCode, 200, "developers.csp returns HTTP 200")
    Set html1 = ..ReadHttpBody(req)
    Do $$$AssertTrue(html1["DEV-1", "developers.csp renders DEV-1 from DB")
    Do $$$AssertTrue(html1["TaskTracker Developers", "developers.csp renders English header")

    Do $$$AssertStatusOK(req.Get("/csp/tasktracker/developerform.csp?mode=rest"), "GET developerform.csp?mode=rest succeeds")
    Do $$$AssertEquals(req.HttpResponse.StatusCode, 200, "developerform.csp REST mode returns HTTP 200")
    Set html2 = ..ReadHttpBody(req)
    Do $$$AssertTrue(html2["submitRest", "developerform.csp REST mode contains submitRest handler")

    Do $$$AssertStatusOK(req.Get("/csp/tasktracker/developerform.csp?mode=soap&OBJID=DEV-1"), "GET developerform.csp?mode=soap succeeds")
    Do $$$AssertEquals(req.HttpResponse.StatusCode, 200, "developerform.csp SOAP edit mode returns HTTP 200")
    Set html3 = ..ReadHttpBody(req)
    Do $$$AssertTrue(html3["soapaction.csp", "developerform.csp SOAP mode targets soapaction.csp")
    Do $$$AssertTrue(html3["test1", "developerform.csp edit mode pre-fills DEV-1 FullName")
}

/// Точка запуску юніт-тестів веб-шару із термінала IRIS.
ClassMethod RunAll() As %Status
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }
    Set ^UnitTestRoot = "/opt/irisapp/src/TaskTracker"
    Return ##class(%UnitTest.Manager).RunTest("Tests:TaskTracker.Tests.WebTests", "/noload/norecursive/nodelete")
}

}
