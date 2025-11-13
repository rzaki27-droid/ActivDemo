tableextension 50954 PurchRcptHeader extends "Purch. Rcpt. Header"
{
    fields
    {
        field(50950; Container; code[10])
        {
            ToolTip = 'Container';
            FieldClass = Normal;
            // CalcFormula = lookup("Purch. Inv. Header".Container where("Order No." = field("Order No.")));
        }
    }
}