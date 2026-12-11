page 50401 "Ponto Accounts"
{
    Caption = 'Ponto Accounts';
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
                    ToolTip = 'The IBAN of the account.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'The description of the account in Ponto.';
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
                    ToolTip = 'The balance according to the bank, at Ponto''s last update.';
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
                field("Bank Time Zone"; Rec."Bank Time Zone")
                {
                    ApplicationArea = All;
                }
                field("Last Import At"; Rec."Last Import At")
                {
                    ApplicationArea = All;
                    ToolTip = 'When Business Central last fetched the transactions.';
                }
                field("Last Import Count"; Rec."Last Import Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'How many new transactions were fetched last time.';
                }
                field("Last Error"; Rec."Last Error")
                {
                    ApplicationArea = All;
                    ToolTip = 'The error of the last fetch, if there was one.';
                    Style = Unfavorable;
                }
                field("Holder Name"; Rec."Holder Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'The name of the account holder.';
                    Visible = false;
                }
                field("Financial Institution Id"; Rec."Financial Institution Id")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Ponto Account Id"; Rec."Ponto Account Id")
                {
                    ApplicationArea = All;
                    ToolTip = 'The ID of the account in Ponto.';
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
                Caption = 'Fetch Accounts';
                ToolTip = 'Fetches the accounts, balances and consent expiry dates from Ponto.';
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
                Caption = 'Fetch Transactions';
                ToolTip = 'Fetches the new transactions of the selected accounts into the payment reconciliation journal.';
                ApplicationArea = All;
                Image = Import;

                trigger OnAction()
                var
                    PontoAccount: Record "Ponto Account";
                    PontoImport: Codeunit "Ponto Import";
                    Total: Integer;
                    DoneMsg: Label '%1 new transactions fetched.', Comment = '%1 = number';
                begin
                    CurrPage.SetSelectionFilter(PontoAccount);
                    if PontoAccount.FindSet(true) then
                        repeat
                            Total += PontoImport.ImportTransactions(PontoAccount);
                        until PontoAccount.Next() = 0;
                    // Eerst de opgehaalde regels vastleggen; daarna afletteren, net als de nachttaak.
                    Commit();
                    if PontoAccount.FindSet() then
                        repeat
                            PontoImport.ApplyAutomatically(PontoAccount);
                        until PontoAccount.Next() = 0;
                    CurrPage.Update(false);
                    Message(DoneMsg, Total);
                end;
            }
            action(OpenJournals)
            {
                Caption = 'Payment Reconciliation Journals';
                ToolTip = 'Open the payment reconciliation journals to apply and post the fetched transactions.';
                ApplicationArea = All;
                Image = PaymentJournal;
                RunObject = page "Pmt. Reconciliation Journals";
            }
        }
        area(Navigation)
        {
            action(Transactions)
            {
                Caption = 'Fetched Transactions';
                ApplicationArea = All;
                Image = Ledger;
                RunObject = page "Ponto Transactions";
                RunPageLink = "Ponto Account Id" = field("Ponto Account Id");
                ToolTip = 'View which transactions of this account have been fetched.';
            }
            action(Setup)
            {
                Caption = 'Ponto Setup';
                ApplicationArea = All;
                Image = Setup;
                RunObject = page "Ponto Setup";
                ToolTip = 'Open the Ponto setup.';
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
