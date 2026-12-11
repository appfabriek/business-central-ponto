table 50401 "Ponto Account"
{
    Caption = 'Ponto-rekening';
    DataClassification = CustomerContent;
    LookupPageId = "Ponto Accounts";
    DrillDownPageId = "Ponto Accounts";

    fields
    {
        field(1; "Ponto Account Id"; Text[50])
        {
            Caption = 'Ponto-ID';
            Editable = false;
        }
        field(2; IBAN; Text[50])
        {
            Caption = 'IBAN';
            Editable = false;
        }
        field(3; Description; Text[100])
        {
            Caption = 'Omschrijving';
            Editable = false;
        }
        field(4; "Holder Name"; Text[100])
        {
            Caption = 'Rekeninghouder';
            Editable = false;
        }
        field(5; "Currency Code"; Code[10])
        {
            Caption = 'Valuta';
            Editable = false;
        }
        field(6; "Current Balance"; Decimal)
        {
            Caption = 'Saldo volgens bank';
            Editable = false;
            AutoFormatType = 1;
        }
        field(7; "Authorization Expires At"; DateTime)
        {
            Caption = 'Toestemming verloopt';
            ToolTip = 'Wanneer de toestemming bij de bank verloopt. Vernieuw die op tijd in Ponto (myponto.com).';
            Editable = false;
        }
        field(8; "Last Synchronized At"; DateTime)
        {
            Caption = 'Laatst bijgewerkt door Ponto';
            ToolTip = 'Wanneer Ponto de rekening voor het laatst bij de bank heeft opgehaald.';
            Editable = false;
        }
        field(10; "Bank Account No."; Code[20])
        {
            Caption = 'Bankrekening';
            ToolTip = 'De bankrekening in Business Central waar de transacties van deze rekening naartoe gaan.';
            TableRelation = "Bank Account";
        }
        field(11; "Import From Date"; Date)
        {
            Caption = 'Ophalen vanaf';
            ToolTip = 'Transacties met een boekdatum vóór deze datum worden niet opgehaald.';
        }
        field(12; Enabled; Boolean)
        {
            Caption = 'Actief';
            ToolTip = 'Alleen actieve rekeningen worden door de nachttaak opgehaald.';
        }
        field(13; "Last Import At"; DateTime)
        {
            Caption = 'Laatst opgehaald';
            Editable = false;
        }
        field(14; "Last Import Count"; Integer)
        {
            Caption = 'Aantal laatst opgehaald';
            Editable = false;
        }
        field(15; "Last Error"; Text[250])
        {
            Caption = 'Laatste fout';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Ponto Account Id")
        {
            Clustered = true;
        }
    }

    procedure AuthorizationExpiresSoon(): Boolean
    begin
        if "Authorization Expires At" = 0DT then
            exit(false);
        exit("Authorization Expires At" < CurrentDateTime() + 14 * 24 * 60 * 60 * 1000);
    end;
}
