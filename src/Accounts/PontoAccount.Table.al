table 50401 "Ponto Account"
{
    Caption = 'Ponto Account';
    DataClassification = CustomerContent;
    LookupPageId = "Ponto Accounts";
    DrillDownPageId = "Ponto Accounts";

    fields
    {
        field(1; "Ponto Account Id"; Text[50])
        {
            Caption = 'Ponto ID';
            Editable = false;
        }
        field(2; IBAN; Text[50])
        {
            Caption = 'IBAN';
            Editable = false;
        }
        field(3; Description; Text[100])
        {
            Caption = 'Description';
            Editable = false;
        }
        field(4; "Holder Name"; Text[100])
        {
            Caption = 'Account Holder';
            Editable = false;
        }
        field(5; "Currency Code"; Code[10])
        {
            Caption = 'Currency';
            Editable = false;
        }
        field(6; "Current Balance"; Decimal)
        {
            Caption = 'Bank Balance';
            Editable = false;
            AutoFormatType = 1;
        }
        field(7; "Authorization Expires At"; DateTime)
        {
            Caption = 'Consent Expires';
            ToolTip = 'When the consent at the bank expires. Renew it in time in Ponto (myponto.com).';
            Editable = false;
        }
        field(8; "Last Synchronized At"; DateTime)
        {
            Caption = 'Last Updated by Ponto';
            ToolTip = 'When Ponto last retrieved the account from the bank.';
            Editable = false;
        }
        field(10; "Bank Account No."; Code[20])
        {
            Caption = 'Bank Account';
            ToolTip = 'The bank account in Business Central that receives the transactions of this account.';
            TableRelation = "Bank Account";
        }
        field(11; "Import From Date"; Date)
        {
            Caption = 'Fetch From';
            ToolTip = 'Transactions with a booking date before this date are not fetched.';
        }
        field(12; Enabled; Boolean)
        {
            Caption = 'Active';
            ToolTip = 'Only active accounts are fetched by the nightly job.';
        }
        field(13; "Last Import At"; DateTime)
        {
            Caption = 'Last Fetched';
            Editable = false;
        }
        field(14; "Last Import Count"; Integer)
        {
            Caption = 'Last Fetch Count';
            Editable = false;
        }
        field(15; "Last Error"; Text[250])
        {
            Caption = 'Last Error';
            Editable = false;
        }
        field(16; "Bank Time Zone"; Text[50])
        {
            Caption = 'Bank Time Zone';
            ToolTip = 'The time zone of the bank according to Ponto, for example Europe/Amsterdam. Business Central uses it to determine the booking date of a transaction. Empty means Central European Time.';
            Editable = false;
        }
        field(17; "Financial Institution Id"; Text[50])
        {
            Caption = 'Ponto Bank ID';
            ToolTip = 'The ID of the bank in Ponto.';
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
