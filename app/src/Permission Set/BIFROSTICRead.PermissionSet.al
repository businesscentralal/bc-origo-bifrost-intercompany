namespace Origo.Bifrost.Intercompany;

/// <summary>
/// Read-only Bifrost Intercompany role. Includes the base role; it has no rights of its own yet.
/// </summary>
permissionset 10036787 "BIFROST ICRead ori"
{
    Assignable = true;
    Access = Public;
    Caption = 'Bifrost Intercompany Read', MaxLength = 30, Comment = 'is-IS=Bifröst MF-viðskipti (lestur)';
    IncludedPermissionSets = "BIFROST IC ori";
}
