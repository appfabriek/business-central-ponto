page 50403 "Ponto Transactions"
{
    Caption = 'Fetched Ponto Transactions';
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
                    ToolTip = 'The booking date at the bank.';
                }
                field("Value Date"; Rec."Value Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'The value date.';
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                    ToolTip = 'The amount. Negative means debited.';
                }
                field("Counterpart Name"; Rec."Counterpart Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'The name of the counterparty.';
                }
                field("Counterpart IBAN"; Rec."Counterpart IBAN")
                {
                    ApplicationArea = All;
                    ToolTip = 'The account of the counterparty.';
                }
                field("Remittance Information"; Rec."Remittance Information")
                {
                    ApplicationArea = All;
                    ToolTip = 'The remittance information or payment reference.';
                }
                field("Bank Account No."; Rec."Bank Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'The bank account in Business Central.';
                }
                field("Statement No."; Rec."Statement No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'The payment reconciliation journal that the transaction was added to.';
                }
                field("Imported At"; Rec."Imported At")
                {
                    ApplicationArea = All;
                    ToolTip = 'When the transaction was fetched.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'The description from the bank.';
                    Visible = false;
                }
                field("End-to-End Id"; Rec."End-to-End Id")
                {
                    ApplicationArea = All;
                    ToolTip = 'The end-to-end ID of the payment.';
                    Visible = false;
                }
                field("Ponto Transaction Id"; Rec."Ponto Transaction Id")
                {
                    ApplicationArea = All;
                    ToolTip = 'The ID of the transaction in Ponto.';
                    Visible = false;
                }
            }
        }
    }
}
