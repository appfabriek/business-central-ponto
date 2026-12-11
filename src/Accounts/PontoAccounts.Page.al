page 50401 "Ponto Accounts"
{
    Caption = 'Ponto-rekeningen';
    PageType = List;
    SourceTable = "Ponto Account";
    ApplicationArea = All;
    UsageCategory = Lists;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Accounts)
            {
                field(IBAN; Rec.IBAN)
                {
                    ApplicationArea = All;
                    ToolTip = 'Het IBAN van de rekening.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'De omschrijving van de rekening in Ponto.';
                }
                field("Bank Account No."; Rec."Bank Account No.")
                {
                    ApplicationArea = All;
                }
                field(Enabled; Rec.Enabled)
                {
                    ApplicationArea = All;
                }
                field("Import From Date"; Rec."Import From Date")
                {
                    ApplicationArea = All;
                }
                field("Current Balance"; Rec."Current Balance")
                {
                    ApplicationArea = All;
                    ToolTip = 'Het saldo volgens de bank, bij de laatste update door Ponto.';
                }
                field("Authorization Expires At"; Rec."Authorization Expires At")
                {
                    ApplicationArea = All;
                    StyleExpr = ExpiryStyle;
                }
                field("Last Synchronized At"; Rec."Last Synchronized At")
                {
                    ApplicationArea = All;
                }
                field("Last Import At"; Rec."Last Import At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Wanneer Business Central de transacties voor het laatst heeft opgehaald.';
                }
                field("Last Import Count"; Rec."Last Import Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Hoeveel nieuwe transacties de laatste keer zijn opgehaald.';
                }
                field("Last Error"; Rec."Last Error")
                {
                    ApplicationArea = All;
                    ToolTip = 'De fout van de laatste keer ophalen, als die er was.';
                    Style = Unfavorable;
                }
                field("Holder Name"; Rec."Holder Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'De naam van de rekeninghouder.';
                    Visible = false;
                }
                field("Ponto Account Id"; Rec."Ponto Account Id")
                {
                    ApplicationArea = All;
                    ToolTip = 'De ID van de rekening in Ponto.';
                    Visible = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshAccounts)
            {
                Caption = 'Rekeningen ophalen';
                ToolTip = 'Haalt de rekeningen, saldi en vervaldatums van de toestemming op bij Ponto.';
                ApplicationArea = All;
                Image = Refresh;

                trigger OnAction()
                var
                    PontoImport: Codeunit "Ponto Import";
                begin
                    PontoImport.RefreshAccounts();
                    CurrPage.Update(false);
                end;
            }
            action(ImportTransactions)
            {
                Caption = 'Transacties ophalen';
                ToolTip = 'Haalt de nieuwe transacties van de geselecteerde rekeningen op naar het betalingsreconciliatiedagboek.';
                ApplicationArea = All;
                Image = Import;

                trigger OnAction()
                var
                    PontoAccount: Record "Ponto Account";
                    PontoImport: Codeunit "Ponto Import";
                    Total: Integer;
                    DoneMsg: Label '%1 nieuwe transacties opgehaald.', Comment = '%1 = aantal';
                begin
                    CurrPage.SetSelectionFilter(PontoAccount);
                    if PontoAccount.FindSet(true) then
                        repeat
                            Total += PontoImport.ImportTransactions(PontoAccount);
                        until PontoAccount.Next() = 0;
                    CurrPage.Update(false);
                    Message(DoneMsg, Total);
                end;
            }
            action(OpenJournals)
            {
                Caption = 'Betalingsreconciliatiedagboeken';
                ToolTip = 'Open de betalingsreconciliatiedagboeken om de opgehaalde transacties te verwerken en te boeken.';
                ApplicationArea = All;
                Image = PaymentJournal;
                RunObject = page "Pmt. Reconciliation Journals";
            }
        }
        area(Navigation)
        {
            action(Transactions)
            {
                Caption = 'Opgehaalde transacties';
                ApplicationArea = All;
                Image = Ledger;
                RunObject = page "Ponto Transactions";
                RunPageLink = "Ponto Account Id" = field("Ponto Account Id");
                ToolTip = 'Bekijk welke transacties van deze rekening al zijn opgehaald.';
            }
            action(Setup)
            {
                Caption = 'Ponto-instellingen';
                ApplicationArea = All;
                Image = Setup;
                RunObject = page "Ponto Setup";
                ToolTip = 'Open de Ponto-instellingen.';
            }
        }
        area(Promoted)
        {
            actionref(RefreshAccounts_Promoted; RefreshAccounts) { }
            actionref(ImportTransactions_Promoted; ImportTransactions) { }
            actionref(OpenJournals_Promoted; OpenJournals) { }
        }
    }

    var
        ExpiryStyle: Text;

    trigger OnAfterGetRecord()
    begin
        ExpiryStyle := 'Standard';
        if Rec.AuthorizationExpiresSoon() then
            ExpiryStyle := 'Unfavorable';
    end;
}
