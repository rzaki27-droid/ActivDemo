tableextension 50955 PurchInvHeader extends "Purch. Inv. Header"
{
    fields
    {
        field(50950; "Container"; code[10])
        {
            Caption = 'Container';
            TableRelation = Container;
        }

        field(50951; "Amount In LCY"; Decimal)
        {
            Caption = 'Amount in LCY';
            DataClassification = ToBeClassified;
        }


    }
}