

tableextension 50956 "ValueEntry" extends "Value Entry"
{
    fields
    {
        field(50950; "Charges Amount"; Decimal)
        {

            Caption = 'Charges Amount';
            FieldClass = FlowField;
            CalcFormula = sum("Value Entry"."Cost Amount (Actual)" where("Item Charge No." = filter(<> ''), "Document No." = field("Document No."), "Document Type" = field("Document Type")));
        }
    }
}
