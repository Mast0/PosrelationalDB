/// Налаштування веб-застосувань IRIS (/csp/tasktracker та /api/tasktracker).
Class TaskTracker.Web.Setup
{

/// Створення або оновлення CSP та REST веб-застосувань у просторі %SYS.
ClassMethod Configure() As %Status
{
    New $Namespace
    Set $Namespace = "%SYS"

    // 1. CSP та SOAP веб-застосування
    Kill cspProps
    Set cspProps("NameSpace") = "USER"
    Set cspProps("Path") = "/opt/irisapp/src/TaskTracker/Web/csp/"
    Set cspProps("AutoCompile") = 0
    Set cspProps("AutheEnabled") = 64
    Set cspProps("MatchRoles") = ":%DB_USER"
    Set cspProps("CSPZENEnabled") = 1
    Set cspProps("InbndWebServicesEnabled") = 1
    Set cspProps("ServeFiles") = 2
    Set cspProps("Recurse") = 1
    Set cspProps("CSRFToken") = 0
    Set cspProps("Timeout") = 60
    Set cspProps("UseCookies") = 2
    Set cspProps("Enabled") = 1
    Set cspProps("Description") = "TaskTracker CSP pages and SOAP endpoint (Lab 8)"
    Set sc1 = ..SaveApp("/csp/tasktracker", .cspProps)

    // 2. RESTful веб-застосування
    Kill restProps
    Set restProps("NameSpace") = "USER"
    Set restProps("DispatchClass") = "TaskTracker.Web.RestService"
    Set restProps("AutheEnabled") = 64
    Set restProps("MatchRoles") = ":%DB_USER"
    Set restProps("CSPZENEnabled") = 1
    Set restProps("InbndWebServicesEnabled") = 1
    Set restProps("Enabled") = 1
    Set restProps("Description") = "TaskTracker RESTful API (Lab 8)"
    Set sc2 = ..SaveApp("/api/tasktracker", .restProps)

    Set $Namespace = "USER"
    Do ##class(%SQL.Statement).%ExecDirect(, "GRANT SELECT, INSERT, UPDATE, DELETE ON TaskTracker_Model.Developer TO UnknownUser")
    Set sc3 = $SYSTEM.CSP.LoadPageDir("/csp/tasktracker", "ck")

    If $$$ISERR(sc1) {
        Return sc1
    }
    If $$$ISERR(sc2) {
        Return sc2
    }
    Return sc3
}

/// Створює або оновлює веб-застосування в Security.Applications.
ClassMethod SaveApp(appName As %String, ByRef props) As %Status
{
    If ##class(Security.Applications).Exists(appName) {
        Return ##class(Security.Applications).Modify(appName, .props)
    }
    Return ##class(Security.Applications).Create(appName, .props)
}

}
