table 50402 "Ponto Transaction"
{
    // Logboek van opgehaalde transacties. Voorkomt dat een transactie twee keer in het dagboek komt,
    // ook nadat het dagboek is geboekt.
    Caption = 'Ponto-transactie';
    DataClassification = CustomerContent;
    LookupPageId = "Ponto Transactions";
    DrillDownPageId = "Ponto Transactions";

    fields
    {
        field(1; "Ponto Transaction Id"; Text[50])
        {
            Caption = 'Ponto-ID';
        }
        field(2; "Ponto Account Id"; Text[50])
        {
            Caption = 'Ponto-rekening';
            TableRelation = "Ponto Account";
        }
        field(3; "Execution Date"; Date)
        {
            Caption = 'Boekdatum';
        }
        field(4; "Value Date"; Date)
        {
            Caption = 'Valutadatum';
        }
        field(5; Amount; Decimal)
        {
            Caption = 'Bedrag';
            AutoFormatType = 1;
        }
        field(6; "Currency Code"; Code[10])
        {
            Caption = 'Valuta';
        }
        field(7; "Counterpart Name"; Text[250])
        {
            Caption = 'Tegenpartij';
        }
        field(8; "Counterpart IBAN"; Text[100])
        {
            Caption = 'Rekening tegenpartij';
        }
        field(9; "Remittance Information"; Text[250])
        {
            Caption = 'Omschrijving';
        }
        field(10; "Remittance Type"; Text[30])
        {
            Caption = 'Soort omschrijving';
        }
        field(11; Description; Text[250])
        {
            Caption = 'Beschrijving bank';
        }
        field(12; "End-to-End Id"; Text[100])
        {
            Caption = 'End-to-end-ID';
        }
        field(13; "Bank Account No."; Code[20])
        {
            Caption = 'Bankrekening';
            TableRelation = "Bank Account";
        }
        field(14; "Statement No."; Code[20])
        {
            Caption = 'Afschriftnr.';
        }
        field(15; "Statement Line No."; Integer)
        {
            Caption = 'Afschriftregelnr.';
        }
        field(16; "Imported At"; DateTime)
        {
            Caption = 'Opgehaald op';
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
