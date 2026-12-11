permissionset 50400 "PONTO"
{
    Caption = 'Ponto Bank Feed';
    Assignable = true;

    Permissions =
        tabledata "Ponto Setup" = RIMD,
        tabledata "Ponto Account" = RIMD,
        tabledata "Ponto Transaction" = RIMD,
        table "Ponto Setup" = X,
        table "Ponto Account" = X,
        table "Ponto Transaction" = X,
        codeunit "Ponto API" = X,
        codeunit "Ponto Import" = X,
        codeunit "Ponto Import Account" = X,
        codeunit "Ponto Apply Account" = X,
        codeunit "Ponto Job" = X,
        page "Ponto Setup" = X,
        page "Ponto Accounts" = X,
        page "Ponto Secret Dialog" = X,
        page "Ponto Transactions" = X;
}
