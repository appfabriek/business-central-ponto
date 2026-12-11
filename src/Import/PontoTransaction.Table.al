table 50402 "Ponto Transaction"
{
    // Logboek van opgehaalde transacties. Voorkomt dat een transactie twee keer in het dagboek komt,
    // ook nadat het dagboek is geboekt.
    Caption = 'Ponto Transaction';
    DataClassification = CustomerContent;
    LookupPageId = "Ponto Transactions";
    DrillDownPageId = "Ponto Transactions";

    fields
    {
        field(1; "Ponto Transaction Id"; Text[50])
        {
            Caption = 'Ponto ID';
        }
        field(2; "Ponto Account Id"; Text[50])
        {
            Caption = 'Ponto Account';
            TableRelation = "Ponto Account";
        }
        field(3; "Execution Date"; Date)
        {
            Caption = 'Booking Date';
        }
        field(4; "Value Date"; Date)
        {
            Caption = 'Value Date';
        }
        field(5; Amount; Decimal)
        {
            Caption = 'Amount';
            AutoFormatType = 1;
        }
        field(6; "Currency Code"; Code[10])
        {
            Caption = 'Currency';
        }
        field(7; "Counterpart Name"; Text[250])
        {
            Caption = 'Counterparty';
        }
        field(8; "Counterpart IBAN"; Text[100])
        {
            Caption = 'Counterparty Account';
        }
        field(9; "Remittance Information"; Text[250])
        {
            Caption = 'Description';
        }
        field(10; "Remittance Type"; Text[30])
        {
            Caption = 'Remittance Type';
        }
        field(11; Description; Text[250])
        {
            Caption = 'Bank Description';
        }
        field(12; "End-to-End Id"; Text[100])
        {
            Caption = 'End-to-End ID';
        }
        field(13; "Bank Account No."; Code[20])
        {
            Caption = 'Bank Account';
            TableRelation = "Bank Account";
        }
        field(14; "Statement No."; Code[20])
        {
            Caption = 'Statement No.';
        }
        field(15; "Statement Line No."; Integer)
        {
            Caption = 'Statement Line No.';
        }
        field(16; "Imported At"; DateTime)
        {
            Caption = 'Fetched At';
        }
    }

    keys
    {
        key(PK; "Ponto Transaction Id")
        {
            Clustered = true;
        }
        key(Account; "Ponto Account Id", "Execution Date")
        {
        }
    }
}
