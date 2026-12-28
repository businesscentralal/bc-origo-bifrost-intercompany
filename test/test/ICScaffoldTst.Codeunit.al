namespace Origo.Bifrost.Intercompany.Test;

using Origo.Bifrost;
using Origo.Bifrost.Intercompany;
using System.Globalization;
using System.Security.AccessControl;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>
/// Asserts that Bifrost Intercompany registers itself with Bifrost Foundation's application registry, answers the Foundation
/// app status event for its own app id only, and works with only its own permission sets, in LCID 1033 and 1039.
/// Help.Apps.Get raises the status event for every installed app, so the tests that call it run without reduced rights;
/// the restricted tests never call it. The suite then passes whichever other Bifrost apps are installed.
/// </summary>
codeunit 99900 "Intercompany Scaffold Tst ori"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Assert: Codeunit "Library Assert";
        LowerPermissions: Codeunit "Library - Lower Permissions";
        PermissionsMock: Codeunit "Permissions Mock";
        OriginalDefaultLanguage: Text;
        AppNameTok: Label 'Bifrost Intercompany', Locked = true;
        FoundationNameTok: Label 'Bifrost Foundation', Locked = true;
        NoExecuteErr: Label '%1 must grant execute on codeunit %2.', Comment = '%1 = the permission set, %2 = the codeunit id', Locked = true;
        AppIdNotFoundErr: Label 'The test app must depend on %1 for this test to resolve its app id.', Comment = '%1 = the app name', Locked = true;

    /// <summary>AC1: registered exactly once with the right id, name, setup page 0 and no HTTP requirement, English.</summary>
    [Test]
    procedure Scenario_AC01_Registered_1033()
    begin
        VerifyRegistered(1033);
    end;

    /// <summary>AC1: registered exactly once with the right id, name, setup page 0 and no HTTP requirement, Icelandic.</summary>
    [Test]
    procedure Scenario_AC01_Registered_1039()
    begin
        VerifyRegistered(1039);
    end;

    /// <summary>AC2: the status answer is given for this app id, English.</summary>
    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure Scenario_AC02_StatusAnswered_1033()
    begin
        VerifyStatus(1033, 'No message types are available yet.');
    end;

    /// <summary>AC2: the status answer is given for this app id, Icelandic.</summary>
    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure Scenario_AC02_StatusAnswered_1039()
    begin
        VerifyStatus(1039, 'Engar skilaboðagerðir');
    end;

    /// <summary>AC3: no answer is given for another app id, English.</summary>
    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure Scenario_AC03_OtherAppIgnored_1033()
    begin
        VerifyOtherApp(1033);
    end;

    /// <summary>AC3: no answer is given for another app id, Icelandic.</summary>
    [Test]
    [TestPermissions(TestPermissions::Disabled)]
    procedure Scenario_AC03_OtherAppIgnored_1039()
    begin
        VerifyOtherApp(1039);
    end;

    /// <summary>AC4: only BIFROST IC ori, English.</summary>
    [Test]
    procedure Scenario_AC04_OwnSet_IC_1033()
    begin
        VerifyRestricted('BIFROST IC ori', 1033);
    end;

    /// <summary>AC4: only BIFROST IC ori, Icelandic.</summary>
    [Test]
    procedure Scenario_AC04_OwnSet_IC_1039()
    begin
        VerifyRestricted('BIFROST IC ori', 1039);
    end;

    /// <summary>AC4: only BIFROST ICRead ori, English.</summary>
    [Test]
    procedure Scenario_AC04_OwnSet_ICRead_1033()
    begin
        VerifyRestricted('BIFROST ICRead ori', 1033);
    end;

    /// <summary>AC4: only BIFROST ICRead ori, Icelandic.</summary>
    [Test]
    procedure Scenario_AC04_OwnSet_ICRead_1039()
    begin
        VerifyRestricted('BIFROST ICRead ori', 1039);
    end;

    /// <summary>AC4: only BIFROST ICFull ori, English.</summary>
    [Test]
    procedure Scenario_AC04_OwnSet_ICFull_1033()
    begin
        VerifyRestricted('BIFROST ICFull ori', 1033);
    end;

    /// <summary>AC4: only BIFROST ICFull ori, Icelandic.</summary>
    [Test]
    procedure Scenario_AC04_OwnSet_ICFull_1039()
    begin
        VerifyRestricted('BIFROST ICFull ori', 1039);
    end;

    /// <summary>Licence administrator opens Bifrost Setup read-only with the app installed, English.</summary>
    [Test]
    procedure Scenario_AC04_LicenceAdmin_OpensReadOnlySetup_1033()
    begin
        VerifySetupAccess(1033);
    end;

    /// <summary>Licence administrator opens Bifrost Setup read-only with the app installed, Icelandic.</summary>
    [Test]
    procedure Scenario_AC04_LicenceAdmin_OpensReadOnlySetup_1039()
    begin
        VerifySetupAccess(1039);
    end;

    local procedure VerifyRegistered(Lcid: Integer)
    var
        TempApps: Record "Registered App ori" temporary;
        AppRegistry: Codeunit "App Registry ori";
        AppId: Guid;
        PreviousLanguage: Integer;
    begin
        AppId := GetAppId();
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(Lcid);
        AppRegistry.GetApps(TempApps);
        AppRegistry.GetApps(TempApps);
        GlobalLanguage(PreviousLanguage);
        TempApps.SetRange("App Id", AppId);
        Assert.AreEqual(1, TempApps.Count(), 'The app must be registered exactly once.');
        TempApps.FindFirst();
        Assert.AreEqual(AppNameTok, TempApps."App Name", 'The registry should carry the app display name.');
        Assert.AreEqual(0, TempApps."Setup Page Id", 'This app has no setup page of its own.');
        Assert.IsFalse(TempApps."Http Required", 'This app calls no external service, so it must not require outbound HTTP.');
    end;

    local procedure VerifyStatus(Lcid: Integer; ExpectedNote: Text)
    var
        Detail: JsonObject;
        Token: JsonToken;
        PreviousLanguage: Integer;
    begin
        PreviousLanguage := SetLanguage(Lcid);
        Detail := InvokeStatus(AppNameTok);
        RestoreLanguage(PreviousLanguage);
        Assert.AreEqual('app', Detail.GetText('statusSource'), 'The app answered: ' + Format(Detail));
        Assert.IsFalse(Detail.GetBoolean('ready'), 'The app has no message types yet, so it is not ready.');
        Assert.IsFalse(Detail.Contains('nextMessageType'), 'No message type is named.');
        Detail.Get('notes', Token);
        Assert.AreEqual(1, Token.AsArray().Count(), 'One note.');
        Token.AsArray().Get(0, Token);
        Assert.IsTrue(Token.AsValue().AsText().Contains(ExpectedNote), 'Note wording: ' + Token.AsValue().AsText());
    end;

    local procedure VerifyOtherApp(Lcid: Integer)
    var
        Detail: JsonObject;
        PreviousLanguage: Integer;
    begin
        PreviousLanguage := SetLanguage(Lcid);
        Detail := InvokeStatus(FoundationNameTok);
        RestoreLanguage(PreviousLanguage);
        Assert.AreNotEqual('app', Detail.GetText('statusSource'), 'Intercompany must not answer for Foundation: ' + Format(Detail));
        Assert.IsFalse(Format(Detail).Contains('No message types are available yet'), 'Foundation entry carries no Intercompany note.');
    end;

    local procedure VerifyRestricted(PermissionSetName: Code[20]; Lcid: Integer)
    var
        TempApps: Record "Registered App ori" temporary;
        AppRegistry: Codeunit "App Registry ori";
        CustomerRef: RecordRef;
        AppId: Guid;
        PreviousLanguage: Integer;
        Count: Integer;
        CanWriteCustomer: Boolean;
        Found: Boolean;
    begin
        // [GIVEN] Permission mocking is active and the app id is resolved
        Assert.IsTrue(PermissionsMock.IsStarted(), 'The test runner must enable permission mocking.');
        AppId := GetAppId();
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(Lcid);

        // [WHEN] Only one of the app's own permission sets (plus the test platform set) is assigned
        LowerPermissions.SetExactPermissionSet(PermissionSetName);
        LowerPermissions.AddPermissionSet('IC Scaffold Test ori');
        AppRegistry.GetApps(TempApps);
        TempApps.SetRange("App Id", AppId);
        Count := TempApps.Count();
        Found := TempApps.FindFirst();
        // A missing execute right stops the test here with the platform's permission error
        Codeunit.Run(Codeunit::"Intercompany Registration ori");
        Codeunit.Run(Codeunit::"Intercompany App Status ori");
        CustomerRef.Open(18);
        CanWriteCustomer := CustomerRef.WritePermission();
        CustomerRef.Close();
        LowerPermissions.SetOutsideO365Scope();
        GlobalLanguage(PreviousLanguage);

        // [THEN] The app registers, the set grants execute on both app codeunits, and gives no rights on Microsoft tables
        Assert.AreEqual(1, Count, 'The app must be registered exactly once.');
        Assert.IsTrue(Found, 'The app must be registered.');
        Assert.AreEqual(AppNameTok, TempApps."App Name", 'The registry should carry the app display name.');
        Assert.AreEqual(0, TempApps."Setup Page Id", 'This app has no setup page of its own.');
        AssertSetGrantsExecute(PermissionSetName, Codeunit::"Intercompany Registration ori");
        AssertSetGrantsExecute(PermissionSetName, Codeunit::"Intercompany App Status ori");
        Assert.IsFalse(CanWriteCustomer, 'The app permission sets must give no write right on Microsoft tables.');
    end;

    local procedure AssertSetGrantsExecute(PermissionSetName: Code[20]; CodeunitId: Integer)
    var
        ExpandedPermission: Record "Expanded Permission";
    begin
        // The codeunits have inherent execute, so running them does not prove what the set itself grants
        ExpandedPermission.SetRange("App ID", GetAppId());
        ExpandedPermission.SetRange("Role ID", PermissionSetName);
        ExpandedPermission.SetRange("Object Type", ExpandedPermission."Object Type"::Codeunit);
        ExpandedPermission.SetRange("Object ID", CodeunitId);
        ExpandedPermission.SetRange("Execute Permission", ExpandedPermission."Execute Permission"::Yes);
        Assert.IsFalse(ExpandedPermission.IsEmpty(), StrSubstNo(NoExecuteErr, PermissionSetName, CodeunitId));
    end;

    local procedure VerifySetupAccess(LanguageId: Integer)
    var
        BifrostSetup: Record "Setup ori";
        TempApps: Record "Registered App ori" temporary;
        AppRegistry: Codeunit "App Registry ori";
        SetupPage: TestPage "Setup ori";
        AppId: Guid;
        PreviousLanguage: Integer;
        IsEditable: Boolean;
        CanWriteSetup: Boolean;
        IsRegistered: Boolean;
    begin
        Assert.IsTrue(PermissionsMock.IsStarted(), 'The test runner must enable permission mocking.');
        AppId := GetAppId();
        BifrostSetup.InsertIfNotExists();
        PreviousLanguage := GlobalLanguage();
        GlobalLanguage(LanguageId);
        LowerPermissions.SetExactPermissionSet('BIFROST LicAdm ori');
        LowerPermissions.AddPermissionSet('IC Scaffold Test ori');

        SetupPage.OpenView();
        IsEditable := SetupPage.Editable();
        CanWriteSetup := BifrostSetup.WritePermission();
        SetupPage.Close();
        AppRegistry.GetApps(TempApps);
        IsRegistered := TempApps.Get(AppId);
        LowerPermissions.SetOutsideO365Scope();
        GlobalLanguage(PreviousLanguage);

        Assert.IsTrue(IsRegistered, 'Bifrost Intercompany must be registered for the licence administrator.');
        Assert.IsFalse(IsEditable, 'A licence administrator must not edit Bifrost Setup.');
        Assert.IsFalse(CanWriteSetup, 'Opening setup must not grant direct setup-write permission.');
    end;

    local procedure GetAppId() AppId: Guid
    var
        TestAppInfo: ModuleInfo;
        Dependency: ModuleDependencyInfo;
    begin
        NavApp.GetCurrentModuleInfo(TestAppInfo);
        foreach Dependency in TestAppInfo.Dependencies() do
            if Dependency.Name() = AppNameTok then
                AppId := Dependency.Id();
        if IsNullGuid(AppId) then
            Error(AppIdNotFoundErr, AppNameTok);
    end;

    local procedure SetLanguage(Lcid: Integer) PreviousLanguage: Integer
    var
        Setup: Record "Setup ori";
        Language: Record Language;
        SetupRef: RecordRef;
        LanguageField: FieldRef;
    begin
        PreviousLanguage := GlobalLanguage();
        Setup.GetRecordOnce();
        SetupRef.GetTable(Setup);
        LanguageField := SetupRef.Field(14);
        OriginalDefaultLanguage := Format(LanguageField.Value);
        Language.SetRange("Windows Language ID", Lcid);
        Language.FindFirst();
        LanguageField.Value := Language.Code;
        SetupRef.Modify();
        GlobalLanguage(Lcid);
    end;

    local procedure RestoreLanguage(PreviousLanguage: Integer)
    var
        Setup: Record "Setup ori";
        SetupRef: RecordRef;
        LanguageField: FieldRef;
    begin
        Setup.GetRecordOnce();
        SetupRef.GetTable(Setup);
        LanguageField := SetupRef.Field(14);
        LanguageField.Value := OriginalDefaultLanguage;
        SetupRef.Modify();
        GlobalLanguage(PreviousLanguage);
    end;

    local procedure InvokeStatus(Subject: Text[250]) Reply: JsonObject
    var
        Dispatcher: Codeunit "Dispatcher ori";
        Request: BigText;
        Response: BigText;
        ResponseType: Text[100];
        TextResponse: Text;
        Token: JsonToken;
    begin
        Request.AddText('{}');
        Dispatcher.Execute(Enum::"Message Type ori"::"Help.Apps.Get", Enum::"Message Version ori"::"1.0", Subject, '', 'application/json', Request, Response, ResponseType, true);
        Response.GetSubText(TextResponse, 1);
        Assert.IsTrue(Reply.ReadFrom(TextResponse), 'Structured dispatch response: ' + TextResponse);
        Assert.AreEqual('Success', Reply.GetText('status'), 'Help.Apps.Get succeeded: ' + TextResponse);
        Reply.Get('result', Token);
        Reply := Token.AsObject();
    end;
}
