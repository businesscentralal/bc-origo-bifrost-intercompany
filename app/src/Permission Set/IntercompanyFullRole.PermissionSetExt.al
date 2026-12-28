namespace Origo.Bifrost.Intercompany;

using Origo.Bifrost;

/// <summary>
/// Includes the matching Bifrost Intercompany permissions in the Foundation Full role.
/// </summary>
permissionsetextension 10036788 "Intercompany Full Role ori" extends "BIFROST Full ori"
{
    IncludedPermissionSets = "BIFROST ICFull ori";
}
