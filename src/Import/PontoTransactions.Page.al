page 50403 "Ponto Transactions"
{
    Caption = 'Opgehaalde Ponto-transacties';
    PageType = List;
    SourceTable = "Ponto Transaction";
    SourceTableView = sorting("Ponto Account Id", "Execution Date") order(descending);
    ApplicationArea = All;
    UsageCategory = History;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Execution Date"; Rec."Execution Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'De boekdatum bij de bank.';
                }
                field("Value Date"; Rec."Value Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'De valutadatum.';
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                    ToolTip = 'Het bedrag. Negatief is afgeschreven.';
                }
                field("Counterpart Name"; Rec."Counterpart Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'De naam van de tegenpartij.';
                }
                field("Counterpart IBAN"; Rec."Counterpart IBAN")
                {
                    ApplicationArea = All;
                    ToolTip = 'De rekening van de tegenpartij.';
                }
                field("Remittance Information"; Rec."Remittance Information")
                {
                    ApplicationArea = All;
                    ToolTip = 'De omschrijving of het betalingskenmerk.';
                }
                field("Bank Account No."; Rec."Bank Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'De bankrekening in Business Central.';
                }
                field("Statement No."; Rec."Statement No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Het betalingsreconciliatiedagboek waar de transactie in is gezet.';
                }
                field("Imported At"; Rec."Imported At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Wanneer de transactie is opgehaald.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'De beschrijving van de bank.';
                    Visible = false;
                }
                field("End-to-End Id"; Rec."End-to-End Id")
                {
                    ApplicationArea = All;
                    ToolTip = 'De end-to-end-ID van de betaling.';
                    Visible = false;
                }
                field("Ponto Transaction Id"; Rec."Ponto Transaction Id")
                {
                    ApplicationArea = All;
                    ToolTip = 'De ID van de transactie in Ponto.';
                    Visible = false;
                }
            }
        }
    }
}
