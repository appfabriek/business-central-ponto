codeunit 50402 "Ponto Job"
{
    // Wordt door de taakwachtrij gestart. Leest alleen: maakt geen synchronisatie aan bij Ponto.
    TableNo = "Job Queue Entry";

    trigger OnRun()
    var
        PontoImport: Codeunit "Ponto Import";
    begin
        PontoImport.ImportAllAccounts();
    end;
}
