namespace Origo.Bifrost.Intercompany;

/// <summary>
/// Full Bifrost Intercompany role. Includes the read role; it has no rights of its own yet.
/// </summary>
permissionset 10036786 "BIFROST ICFull ori"
{
    Assignable = true;
    Access = Public;
    Caption = 'Bifrost Intercompany Full', MaxLength = 30, Comment = 'is-IS=Bifröst MF-viðskipti (fullt)';
    IncludedPermissionSets = "BIFROST ICRead ori";
}
