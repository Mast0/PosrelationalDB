/// HTTP-клієнт (%Net.HttpRequest) для роботи з RESTful сервісом TaskTracker.Web.RestService.
Class TaskTracker.Web.RestClient
{

Parameter SERVER = "localhost";

Parameter PORT = 52773;

Parameter BASEURL = "/api/tasktracker";

/// Підготовка HTTP-запиту з UTF-8 JSON заголовками.
ClassMethod NewRequest() As %Net.HttpRequest
{
    Set req = ##class(%Net.HttpRequest).%New()
    Set req.Server = ..#SERVER
    Set req.Port = ..#PORT
    Set req.HTTPVersion = "1.0"
    Set req.ContentType = "application/json"
    Set req.ContentCharset = "utf-8"
    Return req
}

/// Читання та розбір JSON-відповіді сервера.
ClassMethod ReadJsonResponse(req As %Net.HttpRequest, Output statusCode As %Integer) As %DynamicAbstractObject
{
    Set statusCode = 0
    If '$IsObject(req.HttpResponse) {
        Return {}
    }
    Set statusCode = +req.HttpResponse.StatusCode
    Set raw = ""
    If $IsObject(req.HttpResponse.Data) {
        Do req.HttpResponse.Data.Rewind()
        While 'req.HttpResponse.Data.AtEnd {
            Set raw = raw_req.HttpResponse.Data.Read()
        }
    } Else {
        Set raw = req.HttpResponse.Data
    }
    If raw = "" {
        Return {}
    }
    Try {
        Return ##class(%DynamicAbstractObject).%FromJSON(raw)
    } Catch {
        Set res = {}
        Set res.raw = raw
        Return res
    }
}

/// GET /api/tasktracker/developers
ClassMethod GetAll(Output statusCode As %Integer) As %DynamicArray
{
    Set req = ..NewRequest()
    Set sc = req.Get(..#BASEURL_"/developers")
    If $$$ISERR(sc) {
        Set statusCode = 0
        Return []
    }
    Return ..ReadJsonResponse(req, .statusCode)
}

/// GET /api/tasktracker/developers/:id
ClassMethod GetById(id As %String, Output statusCode As %Integer) As %DynamicObject
{
    Set req = ..NewRequest()
    Set sc = req.Get(..#BASEURL_"/developers/"_$ZConvert(id, "O", "URL"))
    If $$$ISERR(sc) {
        Set statusCode = 0
        Return {}
    }
    Return ..ReadJsonResponse(req, .statusCode)
}

/// POST /api/tasktracker/developers
ClassMethod Create(dto As TaskTracker.Web.DeveloperDTO, Output statusCode As %Integer) As %DynamicObject
{
    Set req = ..NewRequest()
    Set sc = dto.%JSONExportToString(.body)
    If $$$ISERR(sc) {
        Set statusCode = 0
        Return {}
    }
    Do req.EntityBody.Write(body)
    Set sc = req.Post(..#BASEURL_"/developers")
    If $$$ISERR(sc) {
        Set statusCode = 0
        Return {}
    }
    Return ..ReadJsonResponse(req, .statusCode)
}

/// PUT /api/tasktracker/developers/:id
ClassMethod Update(id As %String, dto As TaskTracker.Web.DeveloperDTO, Output statusCode As %Integer) As %DynamicObject
{
    Set req = ..NewRequest()
    Set sc = dto.%JSONExportToString(.body)
    If $$$ISERR(sc) {
        Set statusCode = 0
        Return {}
    }
    Do req.EntityBody.Write(body)
    Set sc = req.Put(..#BASEURL_"/developers/"_$ZConvert(id, "O", "URL"))
    If $$$ISERR(sc) {
        Set statusCode = 0
        Return {}
    }
    Return ..ReadJsonResponse(req, .statusCode)
}

/// DELETE /api/tasktracker/developers/:id
ClassMethod Delete(id As %String, Output statusCode As %Integer) As %DynamicObject
{
    Set req = ..NewRequest()
    Set sc = req.Delete(..#BASEURL_"/developers/"_$ZConvert(id, "O", "URL"))
    If $$$ISERR(sc) {
        Set statusCode = 0
        Return {}
    }
    Return ..ReadJsonResponse(req, .statusCode)
}

/// Демонстрація повного циклу CRUD через REST-клієнт.
ClassMethod Demo()
{
    Try {
        Do ##class(%SYS.NLS.Device).SetIO("UTF8")
    } Catch {
    }

    Write !,"--- Демонстрація REST-клієнта (TaskTracker.Web.RestClient) ---",!
    Do ..Delete("DEV-REST", .cleanCode)

    Set dto = ##class(TaskTracker.Web.DeveloperDTO).%New()
    Set dto.CorporateId = "DEV-REST"
    Set dto.FullName = "REST Тест"
    Set dto.Role = "Backend Developer"
    Set dto.HourlyRate = 250
    Set dto.YearsOfExperience = 4
    Set dto.Email = "rest@example.com"
    Set dto.Phone = "+380501110001"
    Set dto.Telegram = "@rest_dev"

    Set created = ..Create(dto, .code)
    Write "1. POST /developers -> HTTP ",code," | ",created.%ToJSON(),!

    Set fetched = ..GetById("DEV-REST", .code)
    Write "2. GET /developers/DEV-REST -> HTTP ",code," | ",fetched.%ToJSON(),!

    Set dto.FullName = "REST Оновлено"
    Set dto.HourlyRate = 350
    Set dto.Email = "rest.updated@example.com"
    Set updated = ..Update("DEV-REST", dto, .code)
    Write "3. PUT /developers/DEV-REST -> HTTP ",code," | ",updated.%ToJSON(),!

    Set deleted = ..Delete("DEV-REST", .code)
    Write "4. DELETE /developers/DEV-REST -> HTTP ",code," | ",deleted.%ToJSON(),!
    Quit
}

}
