page 50400 "Ponto Setup"
{
    Caption = 'Ponto-instellingen';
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
                Caption = 'Verbinding';

                field("Client ID"; Rec."Client ID")
                {
                    ApplicationArea = All;
                }
                field(SecretStatus; SecretStatusTxt)
                {
                    Caption = 'Client-secret';
                    ToolTip = 'Of de client-secret is ingesteld. De waarde zelf wordt nooit getoond.';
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
                    ToolTip = 'Wanneer de verbinding met Ponto voor het laatst is getest.';
                }
            }
            group(Import)
            {
                Caption = 'Ophalen';

                field("Default Import From"; Rec."Default Import From")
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
                Caption = 'Client-secret instellen';
                ToolTip = 'Stel de client-secret van de Ponto-integratie in. Hij wordt versleuteld bewaard.';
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
                Caption = 'Verbinding testen';
                ToolTip = 'Vraagt een toegangstoken op bij Ponto met de client-ID en client-secret.';
                ApplicationArea = All;
                Image = TestDatabase;

                trigger OnAction()
                var
                    PontoApi: Codeunit "Ponto API";
                    OkMsg: Label 'De verbinding met Ponto werkt.';
                begin
                    PontoApi.TestConnection();
                    Rec."Last Connection Test" := CurrentDateTime();
                    Rec.Modify();
                    Message(OkMsg);
                end;
            }
            action(RefreshAccounts)
            {
                Caption = 'Rekeningen ophalen';
                ToolTip = 'Haalt de rekeningen op die in Ponto gekoppeld zijn.';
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
                Caption = 'Nachttaak inplannen';
                ToolTip = 'Maakt een taak in de wachtrij die elke nacht de transacties ophaalt.';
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
                Caption = 'Ponto-rekeningen';
                ApplicationArea = All;
                Image = BankAccount;
                RunObject = page "Ponto Accounts";
                ToolTip = 'Bekijk de Ponto-rekeningen en koppel ze aan bankrekeningen.';
            }
            action(Transactions)
            {
                Caption = 'Opgehaalde transacties';
                ApplicationArea = All;
                Image = Ledger;
                RunObject = page "Ponto Transactions";
                ToolTip = 'Bekijk welke transacties al zijn opgehaald.';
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
        SetTxt: Label 'Ingesteld';
        NotSetTxt: Label 'Niet ingesteld';
    begin
        if Rec.HasClientSecret() then
            SecretStatusTxt := SetTxt
        else
            SecretStatusTxt := NotSetTxt;
    end;
}
