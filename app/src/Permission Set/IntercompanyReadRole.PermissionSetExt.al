namespace Origo.Bifrost.Intercompany;

using Origo.Bifrost;

/// <summary>
/// Includes the matching Bifrost Intercompany permissions in the Foundation Read role.
/// </summary>
permissionsetextension 10036789 "Intercompany Read Role ori" extends "BIFROST Read ori"
{
    IncludedPermissionSets = "BIFROST ICRead ori";
}
