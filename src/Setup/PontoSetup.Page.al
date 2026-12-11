page 50400 "Ponto Setup"
{
    Caption = 'Ponto Setup';
    PageType = Card;
    SourceTable = "Ponto Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Connection)
            {
                Caption = 'Connection';

                field("Client ID"; Rec."Client ID")
                {
                    ApplicationArea = All;
                }
                field(SecretStatus; SecretStatusTxt)
                {
                    Caption = 'Client Secret';
                    ToolTip = 'Whether the client secret is set. The value itself is never shown.';
                    ApplicationArea = All;
                    Editable = false;
                }
                field("API Base URL"; Rec."API Base URL")
                {
                    ApplicationArea = All;
                }
                field("Last Connection Test"; Rec."Last Connection Test")
                {
                    ApplicationArea = All;
                    ToolTip = 'When the connection to Ponto was last tested.';
                }
            }
            group(Import)
            {
                Caption = 'Fetching';

                field("Default Import From"; Rec."Default Import From")
                {
                    ApplicationArea = All;
                }
                field("Apply Automatically"; Rec."Apply Automatically")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetSecret)
            {
                Caption = 'Set Client Secret';
                ToolTip = 'Set the client secret of the Ponto integration. It is stored encrypted.';
                ApplicationArea = All;
                Image = EncryptionKeys;

                trigger OnAction()
                var
                    SecretDialog: Page "Ponto Secret Dialog";
                begin
                    if SecretDialog.RunModal() <> Action::OK then
                        exit;
                    Rec.SetClientSecret(SecretDialog.GetSecret());
                    UpdateSecretStatus();
                end;
            }
            action(TestConnection)
            {
                Caption = 'Test Connection';
                ToolTip = 'Requests an access token from Ponto with the client ID and client secret.';
                ApplicationArea = All;
                Image = TestDatabase;

                trigger OnAction()
                var
                    PontoApi: Codeunit "Ponto API";
                    OkMsg: Label 'The connection to Ponto works.';
                begin
                    PontoApi.TestConnection();
                    Rec."Last Connection Test" := CurrentDateTime();
                    Rec.Modify();
                    Message(OkMsg);
                end;
            }
            action(RefreshAccounts)
            {
                Caption = 'Fetch Accounts';
                ToolTip = 'Fetches the accounts that are linked in Ponto.';
                ApplicationArea = All;
                Image = Refresh;

                trigger OnAction()
                var
                    PontoImport: Codeunit "Ponto Import";
                begin
                    PontoImport.RefreshAccounts();
                    Page.Run(Page::"Ponto Accounts");
                end;
            }
            action(ScheduleJob)
            {
                Caption = 'Schedule Nightly Job';
                ToolTip = 'Creates a job queue entry that fetches the transactions every night.';
                ApplicationArea = All;
                Image = Calendar;

                trigger OnAction()
                var
                    PontoImport: Codeunit "Ponto Import";
                begin
                    PontoImport.ScheduleNightlyJob();
                end;
            }
        }
        area(Navigation)
        {
            action(Accounts)
            {
                Caption = 'Ponto Accounts';
                ApplicationArea = All;
                Image = BankAccount;
                RunObject = page "Ponto Accounts";
                ToolTip = 'View the Ponto accounts and link them to bank accounts.';
            }
            action(Transactions)
            {
                Caption = 'Fetched Transactions';
                ApplicationArea = All;
                Image = Ledger;
                RunObject = page "Ponto Transactions";
                ToolTip = 'View which transactions have been fetched.';
            }
        }
        area(Promoted)
        {
            actionref(SetSecret_Promoted; SetSecret) { }
            actionref(TestConnection_Promoted; TestConnection) { }
            actionref(RefreshAccounts_Promoted; RefreshAccounts) { }
            actionref(ScheduleJob_Promoted; ScheduleJob) { }
        }
    }

    var
        SecretStatusTxt: Text;

    trigger OnOpenPage()
    begin
        Rec.GetRecordOnce();
        UpdateSecretStatus();
    end;

    local procedure UpdateSecretStatus()
    var
        SetTxt: Label 'Set';
        NotSetTxt: Label 'Not set';
    begin
        if Rec.HasClientSecret() then
            SecretStatusTxt := SetTxt
        else
            SecretStatusTxt := NotSetTxt;
    end;
}
