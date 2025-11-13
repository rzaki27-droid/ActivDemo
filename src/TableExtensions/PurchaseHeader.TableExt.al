tableextension 50952 PurchaseHeader extends "Purchase Header"
{
    fields
    {
        field(50950; "Container"; code[10])
        {
            Caption = 'Container';
            TableRelation = Container;
        }


    }
}