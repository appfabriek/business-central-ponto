table 50400 "Ponto Setup"
{
    Caption = 'Ponto-instellingen';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primaire sleutel';
        }
        field(2; "Client ID"; Text[100])
        {
            Caption = 'Client-ID';
            ToolTip = 'De client-ID van de API-integratie in Ponto (myponto.com, Integraties).';
        }
        field(3; "API Base URL"; Text[250])
        {
            Caption = 'API-adres';
            InitValue = 'https://api.myponto.com';
            ToolTip = 'Het adres van de Ponto API. Normaal https://api.myponto.com, ook voor de sandbox.';
        }
        field(4; "Default Import From"; Date)
        {
            Caption = 'Standaard ophalen vanaf';
            ToolTip = 'Nieuwe gekoppelde rekeningen halen transacties op vanaf deze datum.';
        }
        field(5; "Last Connection Test"; DateTime)
        {
            Caption = 'Laatste verbindingstest';
            Editable = false;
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
