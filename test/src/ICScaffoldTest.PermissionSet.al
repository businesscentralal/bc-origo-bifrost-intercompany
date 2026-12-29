namespace Origo.Bifrost.Intercompany.Test;

using Origo.Bifrost;
using System.Apps;
using System.Environment.Configuration;
using System.TestLibraries.Security.AccessControl;
using System.TestLibraries.Utilities;

/// <summary>
/// Supplies platform reads and execute on the test codeunit and libraries for the restricted tests.
/// Product rights must come from the real product roles.
/// </summary>
permissionset 99901 "IC Scaffold Test ori"
{
    Assignable = true;
    Caption = 'Intercompany test platform', Locked = true;
    IncludedPermissionSets = "Guided Experience - View", "Extension Management - Read";
    Permissions =
        tabledata "NAV App Setting" = r,
        tabledata "Setup ori" = R,
        codeunit "Intercompany Scaffold Tst ori" = X,
        codeunit "Library Assert" = X,
        codeunit "Library - Lower Permissions" = X,
        codeunit "Permissions Mock" = X;
}
