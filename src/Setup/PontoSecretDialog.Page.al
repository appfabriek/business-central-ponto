page 50402 "Ponto Secret Dialog"
{
    Caption = 'Ponto client-secret instellen';
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SecretField; NewSecret)
            {
                Caption = 'Client-secret';
                ToolTip = 'Plak de client-secret van de Ponto-integratie. Hij wordt versleuteld bewaard en daarna nooit meer getoond.';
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
