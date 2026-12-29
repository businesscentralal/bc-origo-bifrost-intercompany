namespace Origo.Bifrost.Intercompany;

/// <summary>
/// Grants execute on the Bifrost Intercompany registration and app status codeunits. It grants no table of the base application.
/// </summary>
permissionset 10036785 "BIFROST IC ori"
{
    Assignable = true;
    Access = Public;
    Caption = 'Bifrost Intercompany', MaxLength = 30, Comment = 'is-IS=Bifröst MF-viðskipti';
    Permissions =
        codeunit "Intercompany Registration ori" = X,
        codeunit "Intercompany App Status ori" = X;
}
