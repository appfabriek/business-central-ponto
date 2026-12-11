page 50402 "Ponto Secret Dialog"
{
    Caption = 'Set Ponto Client Secret';
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SecretField; NewSecret)
            {
                Caption = 'Client Secret';
                ToolTip = 'Paste the client secret of the Ponto integration. It is stored encrypted and never shown again.';
                ExtendedDatatype = Masked;
                ApplicationArea = All;
            }
        }
    }

    var
        [NonDebuggable]
        NewSecret: Text;

    [NonDebuggable]
    procedure GetSecret(): SecretText
    begin
        exit(NewSecret);
    end;
}
