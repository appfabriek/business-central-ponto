codeunit 50404 "Ponto Apply Account"
{
    // Lettert één rekening af in een eigen transactie, zodat een fout de opgehaalde transacties niet terugdraait.
    TableNo = "Ponto Account";

    trigger OnRun()
    var
        PontoImport: Codeunit "Ponto Import";
    begin
        PontoImport.ApplyAutomatically(Rec);
    end;
}
