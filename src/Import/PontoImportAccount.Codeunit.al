codeunit 50403 "Ponto Import Account"
{
    // Haalt één rekening op in een eigen transactie, zodat een fout bij één rekening de andere niet tegenhoudt.
    TableNo = "Ponto Account";

    trigger OnRun()
    var
        PontoImport: Codeunit "Ponto Import";
    begin
        PontoImport.ImportTransactions(Rec);
    end;
}
