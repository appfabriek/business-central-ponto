table 50400 "Ponto Setup"
{
    Caption = 'Ponto Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Client ID"; Text[100])
        {
            Caption = 'Client ID';
            ToolTip = 'The client ID of the API integration in Ponto (myponto.com, Integrations).';
        }
        field(3; "API Base URL"; Text[250])
        {
            Caption = 'API Address';
            InitValue = 'https://api.myponto.com';
            ToolTip = 'The address of the Ponto API. Normally https://api.myponto.com, also for the sandbox.';
        }
        field(4; "Default Import From"; Date)
        {
            Caption = 'Default Fetch From';
            ToolTip = 'Newly linked accounts fetch transactions from this date.';
        }
        field(5; "Last Connection Test"; DateTime)
        {
            Caption = 'Last Connection Test';
            Editable = false;
        }
        field(6; "Apply Automatically"; Boolean)
        {
            Caption = 'Apply Automatically';
            ToolTip = 'After fetching, apply the transactions to open entries, like the Apply Automatically action in the payment reconciliation journal. Applications that you made or accepted yourself are kept. Posting stays manual.';
            InitValue = true;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    var
        SecretKeyTok: Label 'PontoClientSecret', Locked = true;

    procedure GetRecordOnce()
    begin
        if not Get() then begin
            Init();
            Insert();
        end;
    end;

    [NonDebuggable]
    procedure SetClientSecret(NewSecret: SecretText)
    begin
        if NewSecret.IsEmpty() then begin
            if IsolatedStorage.Contains(SecretKeyTok, DataScope::Company) then
                IsolatedStorage.Delete(SecretKeyTok, DataScope::Company);
            exit;
        end;
        IsolatedStorage.SetEncrypted(SecretKeyTok, NewSecret, DataScope::Company);
    end;

    [NonDebuggable]
    procedure GetClientSecret() Secret: SecretText
    begin
        if IsolatedStorage.Contains(SecretKeyTok, DataScope::Company) then
            IsolatedStorage.Get(SecretKeyTok, DataScope::Company, Secret);
    end;

    procedure HasClientSecret(): Boolean
    begin
        exit(IsolatedStorage.Contains(SecretKeyTok, DataScope::Company));
    end;
}
